FROM omarchy-p613-mainline-init:gate2
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    qemu-system-arm patchelf openssh-client && rm -rf /var/lib/apt/lists/*
