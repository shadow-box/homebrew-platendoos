#!/bin/bash
# Point the cask at platendoos's latest (non-prerelease) GitHub release.
# Prints the new version if it changed, nothing if already current.
# Usage: bin/bump.sh [--commit]
set -euo pipefail

repo="idiidk/platendoos"
cd "$(dirname "$0")/.."
cask="Casks/platendoos-patcher.rb"

# /releases/latest redirects to /releases/tag/v<version>; no API token needed.
tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${repo}/releases/latest")
tag=${tag##*/tag/}
version=${tag#v}
[[ ${version} =~ ^[0-9][0-9A-Za-z.+-]*$ ]] || {
  echo "unexpected tag: ${tag}" >&2; exit 1
}

current=$(sed -nE 's/^  version "([^"]+)"/\1/p' "${cask}")
[[ ${version} == "${current}" ]] && exit 0

zip="platendoos-patcher-mac-${version}.zip"
sha=$(curl -fsSL "https://github.com/${repo}/releases/download/${tag}/SHA256SUMS.txt" |
  awk -v f="${zip}" '$2 == f || $2 == "*" f { print $1 }')
[[ ${sha} =~ ^[0-9a-f]{64}$ ]] || {
  echo "no SHA256 for ${zip} in ${tag}" >&2; exit 1
}

sed -i.bak -E \
  -e "s/^  version \".*\"/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"/  sha256 \"${sha}\"/" "${cask}"
rm -f "${cask}.bak"

if [[ ${1:-} == --commit ]]
then
  git add "${cask}"
  git commit -q -m "platendoos-patcher ${version}"
fi
echo "${version}"
