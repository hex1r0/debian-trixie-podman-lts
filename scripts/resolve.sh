#!/usr/bin/env bash
set -euo pipefail
upstream=podman-container-tools/podman
tag=$(gh api --paginate "repos/$upstream/releases?per_page=100" \
  --jq '.[] | select(.draft == false and .prerelease == false) | .tag_name' |
  grep -Ex 'v5\.8\.[0-9]+' | sort -V | tail -1)
ref=$(gh api "repos/$upstream/git/ref/tags/$tag")
[[ $(jq -r .object.type <<<"$ref") == tag ]]
object=$(jq -r .object.sha <<<"$ref")
commit=$(gh api "repos/$upstream/git/tags/$object" | jq -er --arg tag "$tag" \
  'select(.tag == $tag and .verification.verified and .object.type == "commit") | .object.sha')
[[ $commit =~ ^[0-9a-f]{40}$ ]]
revision=$(cat packaging/revision)
[[ $revision =~ ^[1-9][0-9]*$ ]]
release="$tag-trixie.$revision"
existing=$(gh api --paginate "repos/$GITHUB_REPOSITORY/releases?per_page=100" \
  --jq '.[] | select(.draft == false) | .tag_name')
build=true
if grep -Fxq "$release" <<<"$existing"; then build=false; fi
printf 'tag=%s\ncommit=%s\nrelease=%s\nbuild=%s\n' "$tag" "$commit" "$release" "$build" >> "$GITHUB_OUTPUT"
