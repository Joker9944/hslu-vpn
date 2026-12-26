FROM docker.io/library/ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

# The installer's maintainer scripts call systemctl, which a container has no use for.
# hadolint ignore=DL3008
RUN --mount=type=bind,from=deb,source=pulsesecure.deb,target=/tmp/pulsesecure.deb \
    ln -s /bin/true /usr/bin/systemctl \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        /tmp/pulsesecure.deb \
        acl \
        adwaita-icon-theme \
        bzip2 \
        ca-certificates \
        curl \
        dbus \
        dbus-x11 \
        dmidecode \
        fonts-dejavu-core \
        iproute2 \
        libasound2t64 \
        libatk-bridge2.0-0t64 \
        libcups2t64 \
        libgbm1 \
        libnss3 \
        librsvg2-common \
        libwebkit2gtk-4.1-0 \
        libxcomposite1 \
        libxdamage1 \
        libxkbcommon0 \
        libxrandr2 \
        microsocks \
        net-tools \
        perl \
    && /opt/pulsesecure/bin/setup_cef.sh install \
    && /opt/pulsesecure/bin/setup_cef.sh check_installed \
    && rm /usr/bin/systemctl \
    && rm -rf /var/lib/apt/lists/*

# The daemon execs nmcli by absolute path; a failed exec leaves a stray daemon fork behind.
RUN printf '#!/bin/sh\nexit 0\n' > /usr/bin/nmcli && chmod 755 /usr/bin/nmcli

COPY entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
