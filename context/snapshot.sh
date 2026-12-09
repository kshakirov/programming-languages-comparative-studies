#!/bin/sh
set -eu

repo=kshakirov/programming-languages-comparative-studies
stamp=$(date -u +%Y%m%dT%H%M%SZ)
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
mkdir -p context/issues context/wiki
test ! -e "context/issues/$stamp"
test ! -e "context/wiki/$stamp"
mkdir "$tmp/issues" "$tmp/wiki"

gh api --paginate "repos/$repo/issues?state=all&per_page=100" \
  --jq '.[] | select(has("pull_request") | not) | .number' > "$tmp/numbers"
while IFS= read -r number; do
  gh issue view "$number" -R "$repo" \
    --json number,title,body,state,author,comments,labels,createdAt,updatedAt,url \
    > "$tmp/issues/$number.json"
done < "$tmp/numbers"

git clone --quiet "https://github.com/$repo.wiki.git" "$tmp/source"
git -C "$tmp/source" archive -o "$tmp/wiki.tar" HEAD
tar -xf "$tmp/wiki.tar" -C "$tmp/wiki"
git -C "$tmp/source" rev-parse HEAD > "$tmp/wiki/REVISION"

mv "$tmp/issues" "context/issues/$stamp"
mv "$tmp/wiki" "context/wiki/$stamp"
printf '%s\n' "Снимки сохранены: $stamp"
