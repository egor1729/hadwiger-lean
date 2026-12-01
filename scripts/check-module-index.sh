#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
lake build mk_all
mk_all="$(lake env sh -c 'command -v mk_all')"

temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
cp -R Hadwiger "$temp/"
# mk_all compares the generated barrel verbatim. Check the content after its license header.
sed '1,/^-\/$/d' Hadwiger.lean > "$temp/Hadwiger.lean"
(
  cd "$temp"
  "$mk_all" --check --lib Hadwiger
)
