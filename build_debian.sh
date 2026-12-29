#!/bin/bash
set -euo pipefail

luarocks_VERSION=${1:-}
BUILD_VERSION=${2:-}
ARCH=${3:-all}

if [ -z "$luarocks_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <luarocks_version> <build_version> [all]"
    echo "Example: $0 3.13.0 1"
    echo "luarocks is written in Lua: one Architecture: all package serves every machine."
    exit 1
fi

if [ "$ARCH" != "all" ]; then
    echo "❌ luarocks is Architecture: all, the only valid architecture is 'all'"
    exit 1
fi

# One package for every suite and architecture. The fixed ~griffo keeps it
# below the distro's own build of the same version.
FULL_VERSION="${luarocks_VERSION}-${BUILD_VERSION}~griffo"
UPSTREAM_TARBALL="luarocks-${luarocks_VERSION}.upstream.tar.gz"

echo "🚀 Building luarocks ${FULL_VERSION} (all)"

rm -f "$UPSTREAM_TARBALL"
if ! wget -q "https://github.com/luarocks/luarocks/archive/refs/tags/v${luarocks_VERSION}.tar.gz" -O "$UPSTREAM_TARBALL"; then
    echo "❌ Failed to download the luarocks ${luarocks_VERSION} source"
    exit 1
fi

# (grep without -q: an early exit would SIGPIPE tar under pipefail)
# The tarball must extract to luarocks-<version>/ with the Lua sources in it
if ! tar -tzf "$UPSTREAM_TARBALL" | grep -x "luarocks-${luarocks_VERSION}/src/bin/luarocks" > /dev/null; then
    echo "❌ Unexpected tarball layout: luarocks-${luarocks_VERSION}/src/bin/luarocks not found"
    exit 1
fi

# The binary package is built by debhelper from debian/, exactly like the
# source package, so both paths produce the same files.
docker build . -t "luarocks-all" \
    --build-arg luarocks_VERSION="$luarocks_VERSION" \
    --build-arg FULL_VERSION="$FULL_VERSION" \
    --build-arg UPSTREAM_TARBALL="$UPSTREAM_TARBALL"

id="$(docker create "luarocks-all")"
docker cp "$id:/luarocks_${FULL_VERSION}_all.deb" - > "./luarocks_${FULL_VERSION}_all.deb"
tar -xf "./luarocks_${FULL_VERSION}_all.deb"
docker rm "$id" > /dev/null

rm -f "$UPSTREAM_TARBALL"

echo "✅ Built luarocks_${FULL_VERSION}_all.deb"
ls -la luarocks_*.deb
