#!/bin/bash
set -euo pipefail

# Best-effort: not writable on all runners, and the build works without it.
sudo sh -c 'echo -1 > /proc/sys/fs/binfmt_misc/cli' || true
sudo sh -c 'echo -1 > /proc/sys/fs/binfmt_misc/status' || true

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
rm -fR cosmocc* 7zip
curl -fJLOs "https://github.com/sireum/cosmopolitan/releases/download/$COSMOCC_RELEASE/$COSMOCC_RELEASE.zip"
curl -fJLOs "https://github.com/sireum/cosmopolitan/releases/download/$COSMOCC_RELEASE/$COSMOCC_RELEASE.zip.sha256"
sha256sum -c "$COSMOCC_RELEASE.zip.sha256"
mkdir cosmocc
cd cosmocc
unzip -qq "../$COSMOCC_RELEASE.zip"
cd ..
export PATH="$(pwd)/cosmocc/bin:$PATH"
git clone https://github.com/ip7z/7zip
cd 7zip
git checkout "$P7ZIP_V"

# Apply patches (git apply fails loudly if hunks don't match)
git apply "$SCRIPT_DIR/patches/01-rename-last-error-remove-werror.patch"
git apply "$SCRIPT_DIR/patches/02-comspec-unix-extension.patch"

cd CPP/7zip/Bundles/Alone2
make -j -f makefile.gcc CC=cosmocc CXX=cosmoc++
cp _o/7zz "$GITHUB_WORKSPACE"
