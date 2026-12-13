# Pull base image.
FROM jlesage/baseimage-gui:debian-13-v4.15.3@sha256:1ee0d34e84660e8432251aef6252d3c04fed39e1209dfefe68ca8403d5f27dcd

ENV TERM=xterm
# renovate: datasource=gitlab-tags depName=mediathekview/MediathekView
ENV MEDIATHEK_VERSION=15.0.0

# Locale needed for storing files with umlaut.
RUN \
    add-pkg apt-utils locales && \
    sed-patch 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && \
    locale-gen

ENV LC_ALL=en_US.UTF-8
ENV LANGUAGE=en_US.UTF-8
ENV LANG=en_US.UTF-8

# Runtime deps.
RUN \
    add-pkg \
        wget \
        ca-certificates \
        procps \
        vlc \
        ffmpeg \
        libxtst6 \
        libxrender1 \
        libxi6 \
        libxext6

# Maximize only the main/initial window.
COPY src/main-window-selection.xml /etc/openbox/main-window-selection.xml

# Set environment variables.
ENV APP_NAME="Mediathekview" \
    S6_KILL_GRACETIME=8000

# Define mountable directories.
VOLUME ["/config"]
VOLUME ["/output"]

# Metadata.
LABEL \
      org.label-schema.name="mediathekview" \
      org.label-schema.description="Docker container for Mediathekview" \
      org.label-schema.version=$MEDIATHEK_VERSION \
      org.label-schema.vcs-url="https://github.com/jneisener/docker-mediathekview" \
      org.label-schema.schema-version="1.0"

# Define software download URLs.
ARG MEDIATHEKVIEW_BASE_URL=https://download.mediathekview.de/stabil

# Download MediathekView for the target architecture and verify it against
# the SHA-512 checksum published next to it.
ARG TARGETARCH
RUN \
    case "$TARGETARCH" in \
        amd64) SUFFIX=linux ;; \
        arm64) SUFFIX=linux-aarch64 ;; \
        *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac && \
    URL="${MEDIATHEKVIEW_BASE_URL}/MediathekView-${MEDIATHEK_VERSION}-${SUFFIX}.tar.gz" && \
    wget -q "$URL" -O /tmp/MediathekView.tar.gz && \
    wget -q "$URL.SHA-512" -O /tmp/MediathekView.tar.gz.SHA-512 && \
    echo "$(awk '{print $1}' /tmp/MediathekView.tar.gz.SHA-512)  /tmp/MediathekView.tar.gz" | sha512sum -c - && \
    tar xf /tmp/MediathekView.tar.gz -C /opt && \
    rm -f /tmp/MediathekView.tar.gz /tmp/MediathekView.tar.gz.SHA-512

COPY src/startapp.sh /startapp.sh

# Docker image version is provided via build arg. Kept last because it changes
# on every build.
ARG DOCKER_IMAGE_VERSION=
RUN \
    set-cont-env APP_VERSION "$MEDIATHEK_VERSION" && \
    set-cont-env DOCKER_IMAGE_VERSION "$DOCKER_IMAGE_VERSION"
