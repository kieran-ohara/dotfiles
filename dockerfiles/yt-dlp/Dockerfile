FROM python:3-alpine

# ffmpeg merges separate video/audio streams; deno runs yt-dlp-ejs (pulled in
# by the "default" extra), without which YouTube extraction is incomplete.
RUN apk add --no-cache \
    ffmpeg \
    deno

RUN pip install --no-cache-dir "yt-dlp[default]"

WORKDIR /workdir

ENTRYPOINT ["yt-dlp"]
