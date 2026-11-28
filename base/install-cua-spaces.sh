#!/bin/sh
set -eu

case "$(uname -m)" in
    x86_64) ;;
    *) exit 0 ;;
esac

version="0.41.25"
archive="cua-spaces-$version-linux-x64.deb"
sha256="bffbf21deb9250e07ef733068c0b3e41d2ddbc2f7ad30b29f24a1c8126d2d586"
workdir="$(mktemp -d)"
trap 'rm -rf -- "$workdir"' EXIT

if [ "$#" -eq 1 ]; then
    cp -- "$1" "$workdir/$archive"
else
    curl -fsSL --retry 2 "https://github.com/trycua/cua/releases/download/cua-spaces-v$version/$archive" -o "$workdir/$archive"
fi
cd "$workdir"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
DEBIAN_FRONTEND="noninteractive" apt-get install --yes "./$archive"
