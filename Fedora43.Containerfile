# syntax=docker/dockerfile:1
FROM fedora:43

ARG USER_NAME=developer
ARG WORKDIR=/tmp/install
ENV USER_NAME=$USER_NAME
ENV WORKDIR=$WORKDIR

RUN dnf update -y && \
    dnf install -y --nodocs --setopt=install_weak_deps=False \
      sudo \
      git \
      gcc \
      curl \
      wget \
      vim \
      fontconfig \
      unzip \
      awk \
      socat \
      procps \
      jq \
      zsh \
      python3-pip \
      podman && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

WORKDIR $WORKDIR

# Copy scripts and install
COPY --chmod=755 scripts/base/*.sh ./
RUN ./user.sh

USER $USER_NAME

# Copy Oh-My-Taskfiles scripts and install
COPY --chown=$USER_NAME:$USER_NAME --chmod=755 scripts/omt/*.sh ./
RUN ./omt.sh && \
    ./omt-tools.sh && \
    ./omt-languages.sh && \
    ./omt-apps.sh

USER root

RUN dnf clean all && \
    rm -rf /var/cache/dnf \
          /tmp/* /var/tmp/* \
          /root/.cache \
          /root/.local/share/recently-used.xbel \
          /var/log/* \
          /usr/share/doc \
          /usr/share/man \
          /usr/share/info \
          /usr/share/locale \
          /usr/lib/python*/test \
          /usr/lib/python*/unittest \
          /usr/share/i18n/locales && \
    find / -name "*.pyc" -delete 2>/dev/null && \
    find / -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null; true

WORKDIR /home/$USER_NAME

LABEL org.opencontainers.image.source=https://github.com/NeonTowel/wsl-images
LABEL org.opencontainers.image.description="Preconfigured Fedora WSL"
LABEL org.opencontainers.image.licenses=MIT
LABEL org.opencontainers.image.authors="https://github.com/NeonTowel"
LABEL vendor=NeonTowel

USER $USER_NAME
