[![Docker Image Build Status](https://img.shields.io/github/actions/workflow/status/jneisener/docker-mediathekview/build-image.yml?branch=master&label=docker%20build)](https://github.com/jneisener/docker-mediathekview/actions/workflows/build-image.yml)
[![GitHub-Releases](https://img.shields.io/github/v/release/jneisener/docker-mediathekview)](https://github.com/jneisener/docker-mediathekview/releases)
[![Docker Pulls](https://img.shields.io/docker/pulls/jneisener/mediathekview)](https://hub.docker.com/r/jneisener/mediathekview)

# docker-mediathekview
X11rdp Version of Mediathekview
## About
Using this container allows you to run Mediathekview as a service and control it via webbrowser like Firefox or Chrome.
The X11rdp feature is inherited from [https://github.com/jlesage/docker-baseimage-gui](https://github.com/jlesage/docker-baseimage-gui).

This is a fork of [conrad784/docker-mediathekview-webinterface](https://github.com/conrad784/docker-mediathekview-webinterface). Differences:

* Images for `linux/amd64` and `linux/arm64`, each with the matching MediathekView build.
* Based on Debian 13; MediathekView and the base image are kept up to date automatically (Renovate).
* The MediathekView download is verified against its published SHA-512 checksum.
* The app runs as user `1000` by default instead of root. Set `USER_ID`/`GROUP_ID` to change that.
* Images carry a signed build provenance attestation (see [Verifying the image](#verifying-the-image)).

## Installation
### Manual

1. Download Dockerfile or clone the repository.
2. Run `docker build .` to create the docker image.
3. Wait until build process is finished.

### Pre-build
The Github repository is automatically build by Github Actions.
You can pull it from Docker Hub or the GitHub Container Registry:
```
docker pull jneisener/mediathekview:latest
docker pull ghcr.io/jneisener/mediathekview:latest
```
Tags:

* `latest`: the newest build.
* `<MediathekView version>`, e.g. `15.0.0`: the newest build of that MediathekView version.
* `<MediathekView version>-<timestamp>`, e.g. `15.0.0-20261213183000`: one specific build; never changes.

## Running it
For additional configuration options, have a look at the [available environment-variables](https://github.com/jlesage/docker-baseimage-gui#environment-variables).
For basic usage, just use
```
docker run -it -p 127.0.0.1:5800:5800 --rm \
    -v $HOME/.mediathek3:/config:rw \
    -v <path to your media files>:/output:rw \
    jneisener/mediathekview:latest
```

If you are switching from an image that ran as root, the container takes ownership of `/config` 
on startup, but files already in `/output` may still be owned by root. Either `chown` them to 
`1000:1000` or set `-e USER_ID=0 -e GROUP_ID=0` to keep running as root.

## Verifying the image
Every image built from `master` has a signed build provenance attestation,
which shows it was built by this repository's workflow from a specific commit:
```
gh attestation verify oci://docker.io/jneisener/mediathekview:latest \
    --owner jneisener \
    --signer-workflow jneisener/docker-mediathekview/.github/workflows/build-image.yml \
    --source-ref refs/heads/master \
    --deny-self-hosted-runners
```

## Developing
Make your changes, then build new version:
`docker build --rm -t mymediathek -f Dockerfile .`

Run the container with some testing environment:
`docker run --name mymedia -p 127.0.0.1:5800:5800 --rm -it -e USER_ID=99 -e GROUP_ID=99 -e KEEP_APP_RUNNING=1 -v /tmp/mediathek_config:/config:rw -v /tmp/mediathek_downloads:/output:rw  mymediathek:latest`

attach to running container and debug:
`docker exec -it mymedia bash`
