# OM AUTO HOSTING BOT - Render Free (Docker, कोई Card नहीं)
# GitHub repo "om-auto-hosting" में सिर्फ़ ये Dockerfile और ZIP रहती है. नई ZIP हमेशा नए नाम से डालें:
#   OM_AUTO_HOSTING_v3.zip, OM_AUTO_HOSTING_v4.zip ... (Dockerfile बदलने की जरूरत नहीं; सबसे नया नाम अपने-आप चुना जाता है)
FROM python:3.11-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    NO_UPDATE_NOTIFIER=1 \
    RENDER=true

RUN apt-get update \
 && apt-get install -y --no-install-recommends nodejs npm gcc libc6-dev libffi-dev libssl-dev ca-certificates util-linux unzip \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Repo की सारी फाइलें अस्थायी जगह में; उनमें से सबसे नई OM_AUTO_HOSTING*.zip चुनकर खोलते हैं.
COPY . /src

RUN set -eux; \
    ZIP="$(ls /src | grep -E '^OM_AUTO_HOSTING.*\.zip$' | sort -V | tail -n 1)"; \
    test -n "$ZIP" || (echo "ERROR: repo में OM_AUTO_HOSTING*.zip नहीं मिली" && exit 1); \
    echo "उपयोग हो रही ZIP: $ZIP"; \
    unzip -q "/src/$ZIP" -d /tmp/unz; \
    cp -a /tmp/unz/OM_AUTO_HOSTING/. /app/; \
    test -f /app/render_main.py; \
    pip install -r /app/requirements.txt; \
    rm -rf /tmp/unz /src

EXPOSE 10000
CMD ["python", "render_main.py"]
