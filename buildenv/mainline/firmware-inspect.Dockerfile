# Local FAT extraction tools; payloads are supplied as read-only bind mounts.
FROM omarchy-p613-mainline:gate2
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mtools && rm -rf /var/lib/apt/lists/*
