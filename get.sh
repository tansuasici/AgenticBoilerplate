#!/usr/bin/env bash
#
# get.sh: download the latest release of AgenticBoilerplate and run its install.sh
#
#   curl -fsSL https://raw.githubusercontent.com/tansuasici/AgenticBoilerplate/main/get.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/tansuasici/AgenticBoilerplate/main/get.sh | bash -s -- --update
#
# Takes the same arguments as install.sh. Needs bash, curl and tar.
#
main() {
  set -euo pipefail
  local repo=https://github.com/tansuasici/AgenticBoilerplate latest tag
  # /releases/latest redirects to the newest release's page, which ends in its tag.
  latest="$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/releases/latest")" ||
    { echo "get: can't reach GitHub" >&2; exit 1; }
  tag="${latest##*/}"
  case "$tag" in v[0-9]*) ;; *) echo "get: no release found at $latest" >&2; exit 1 ;; esac
  tmp="$(mktemp -d)"
  trap 'rm -rf "${tmp:?}"' EXIT
  curl -fsSL "$repo/archive/refs/tags/$tag.tar.gz" | tar -xzf - -C "$tmp" --strip-components=1 ||
    { echo "get: downloading $tag failed" >&2; exit 1; }
  bash "$tmp/install.sh" "$@" </dev/null
}
# In braces, so that a download of this file that stops halfway runs nothing.
{
  main "$@"
  exit
}
