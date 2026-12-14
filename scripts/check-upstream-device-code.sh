#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
# Lists upstream changes since the last ported commit, and which of these
# affect device code - and thus have to be ported to slang by hand; see
# doc/VulkanBackend.md. Only fetches and reports, never changes any files.
#
# usage: check-upstream-device-code.sh [<sync commit>]
#   default is the "Last upstream commit that is ported" in that document
# exit code: 0 nothing to do, 1 there are changes to port or merge, 2 error
set -euo pipefail
trap 'echo "error: check did not complete" >&2; exit 2' ERR
cd "$(git rev-parse --show-toplevel)"

sync="${1:-$(sed -n 's/^| \*\*Last upstream commit that is ported\*\* | `\([0-9a-f]*\)`.*/\1/p' doc/VulkanBackend.md)}"
[[ -n "$sync" ]] || { echo "error: no sync commit in doc/VulkanBackend.md" >&2; exit 2; }

# name, repository, branch
upstreams=(
  "nvidia   https://github.com/NVIDIA/barney   main"
  "ingowald https://github.com/ingowald/barney main"
  "ingowald https://github.com/ingowald/barney iw/pynari-wheels"
)
# everything that has a slang counterpart, or is shared with one
paths=(barney/native barney/rtcore submodules/cuBQL submodules/owl 3rdParty/nanovdb)
# what device code looks like in files whose type doesn't already tell. All
# headers get listed: structs that the device reads often have no such marker
marker='__rtc_(device|both|global|launch)|RTC_(DEVICE_CODE|EXPORT|DECLARE)|__(both|global|device|cubql_[a-z]+)__|__cubql_|struct (DD|Globals)'

is_device_code() { # <commit> <file>
  case "$2" in
    submodules/*|3rdParty/*|*.cu|*.cuh|*.h|*.inl) return 0 ;;
  esac
  git grep -qE "$marker" "$1" -- "$2" 2>/dev/null
}

found=0
for u in "${upstreams[@]}"; do
  read -r name url branch <<< "$u"
  ref="refs/upstream/$name/$branch"
  git fetch -q --no-tags --no-recurse-submodules "$url" "+refs/heads/$branch:$ref"
  git cat-file -e "$sync^{commit}"
  echo "=== $url $branch ($(git rev-parse --short "$ref")), since $sync"
  if [[ "$branch" == iw/pynari-wheels ]]; then
    # this one has to get merged completely, including host code
    unmerged=$(git log --reverse --no-merges --format='    %h %ad %s' --date=short "HEAD..$ref")
    if [[ -n "$unmerged" ]]; then found=1; echo "not merged yet:"; echo "$unmerged"; fi
  fi
  commits=$(git rev-list --reverse --no-merges "$sync..$ref" -- "${paths[@]}")
  any=0
  for c in $commits; do
    files=()
    while IFS= read -r f; do
      if is_device_code "$c" "$f" || is_device_code "$c^" "$f"; then files+=("$f"); fi
    done < <(git diff-tree --no-commit-id --name-only --no-renames -r "$c" -- "${paths[@]}")
    if (( ${#files[@]} )); then
      any=1; found=1
      git log -1 --format='%h %ad %s' --date=short "$c"
      printf '    %s\n' "${files[@]}"
    fi
  done
  if (( ! any )); then echo "no changes to device code"; fi
done
exit $found
