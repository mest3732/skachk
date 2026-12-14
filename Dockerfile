# Build the lightweight YouTube PO-token HTTP provider.
FROM node:24-alpine AS pot-builder
RUN apk add --no-cache git python3 make g++ pkgconf cairo-dev pango-dev jpeg-dev giflib-dev librsvg-dev pixman-dev
WORKDIR /tmp/bgutil-ytdlp-pot-provider
RUN git clone --depth 1 --branch 2.0.2 https://github.com/Brainicism/bgutil-ytdlp-pot-provider.git .
WORKDIR /tmp/bgutil-ytdlp-pot-provider/server
RUN npm ci --no-audit --no-fund && npx tsc

# Keep Cobalt and its token provider in one Render service/container so both
# use the same outbound IP address when talking to YouTube.
FROM ghcr.io/imputnet/cobalt:11
USER root
RUN apk add --no-cache cairo pango jpeg giflib librsvg pixman
COPY --from=pot-builder /tmp/bgutil-ytdlp-pot-provider/server/node_modules /opt/bgutil/node_modules
COPY --from=pot-builder /tmp/bgutil-ytdlp-pot-provider/server/build /opt/bgutil/build
COPY start.sh /start.sh
RUN chmod 755 /start.sh
ENV YOUTUBE_SESSION_SERVER=http://127.0.0.1:4416/
CMD ["/start.sh"]
