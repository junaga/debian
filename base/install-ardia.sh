#!/bin/sh
set -eu

case "$(uname -m)" in
    x86_64) ;;
    *) exit 0 ;;
esac

version=0.2.49
archive="Ardia-$version-linux-x64.tar.xz"
sha256=4e070d9accade938450f26575eb71f97e81bf774acbe38764c6e44d9d7aeec54
workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

if [ "$#" -eq 1 ]; then
    cp -- "$1" "$workdir/$archive"
else
    curl -fsSL --retry 2 "https://github.com/ardia-browser/ardia/releases/download/v$version/$archive" -o "$workdir/$archive"
fi
cd "$workdir"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
tar -xJf "$archive"
bash ardia/install.sh
