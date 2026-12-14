# Build the official Cobalt-compatible YouTube session generator.
FROM node:24-alpine AS pot-builder
RUN apk add --no-cache git python3 py3-pip
WORKDIR /opt/yt-session-generator
RUN git clone --depth 1 https://github.com/imputnet/yt-session-generator.git .
RUN python3 -m venv /opt/yt-session-generator/venv \
    && /opt/yt-session-generator/venv/bin/pip install --no-cache-dir -r requirements.txt \
    && sed -i 's/nodriver.start(headless=False,/nodriver.start(headless=False, no_sandbox=True,/' /opt/yt-session-generator/potoken_generator/extractor.py

# Cobalt and its session generator run in one container and share one public IP.
FROM ghcr.io/imputnet/cobalt:11
USER root
RUN apk add --no-cache python3 chromium chromium-chromedriver xvfb nss freetype harfbuzz ca-certificates ttf-freefont
COPY --from=pot-builder /opt/yt-session-generator /opt/yt-session-generator
COPY start.sh /start.sh
RUN chmod 755 /start.sh
ENV YOUTUBE_SESSION_SERVER=http://127.0.0.1:8080/
CMD ["/start.sh"]
