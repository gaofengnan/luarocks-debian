# Oldest supported suite: dpkg-deb's xz output and debhelper's maintainer
# script snippets are read by every suite's dpkg.
FROM debian:bookworm

ARG luarocks_VERSION
ARG FULL_VERSION
ARG UPSTREAM_TARBALL

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential debhelper dh-lua lua5.1 liblua5.1-dev txt2man wget unzip \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /build
COPY ${UPSTREAM_TARBALL} /build/
RUN tar -xzf ${UPSTREAM_TARBALL} && rm ${UPSTREAM_TARBALL}
COPY debian /build/luarocks-${luarocks_VERSION}/debian

WORKDIR /build/luarocks-${luarocks_VERSION}
RUN printf 'luarocks (%s) stable; urgency=medium\n\n  * New upstream release %s.\n\n -- Dario Griffo <dariogriffo@gmail.com>  %s\n' \
      "$FULL_VERSION" "$luarocks_VERSION" "$(date -R)" > debian/changelog \
 && dpkg-buildpackage -b -us -uc \
 && mv /build/luarocks_${FULL_VERSION}_all.deb /
