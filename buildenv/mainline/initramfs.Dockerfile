FROM omarchy-p613-mainline:gate2
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    busybox-static dropbear-bin procps && rm -rf /var/lib/apt/lists/*
