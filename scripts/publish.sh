#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: scripts/publish.sh TAG KEY.pem SERIAL [RELEASE_DIR]

Uploads every .spk archive in RELEASE_DIR to a new GitHub release and writes
a signed repository index. RELEASE_DIR defaults to out/release.

Environment:
  GH_REPO    GitHub repository, defaults to SilenLinux/packages
  SPK        SPK executable, defaults to spk
  INDEX_OUT  Signed index path, defaults to index.signed
EOF
}

if (( $# < 3 || $# > 4 )); then
    usage >&2
    exit 2
fi

tag=$1
key=$2
serial=$3
release_dir=${4:-out/release}
repo=${GH_REPO:-SilenLinux/packages}
spk=${SPK:-spk}
index=${INDEX_OUT:-index.signed}

[[ $tag =~ ^packages-[0-9]{4}\.[0-9]{2}\.[0-9]{2}$ ]] || {
    echo "invalid tag: $tag" >&2
    exit 1
}
[[ $serial =~ ^[0-9]+$ ]] || {
    echo "invalid serial: $serial" >&2
    exit 1
}
[[ -f $key ]] || {
    echo "missing signing key: $key" >&2
    exit 1
}
[[ -d $release_dir ]] || {
    echo "missing release directory: $release_dir" >&2
    exit 1
}
[[ ! -e $index ]] || {
    echo "refusing to overwrite $index" >&2
    exit 1
}
command -v "$spk" >/dev/null || {
    echo "missing SPK executable: $spk" >&2
    exit 1
}
command -v gh >/dev/null || {
    echo "missing GitHub CLI: gh" >&2
    exit 1
}

mapfile -t archives < <(find "$release_dir" -maxdepth 1 -type f -name '*.spk' -print | sort)
(( ${#archives[@]} > 0 )) || {
    echo "no .spk archives in $release_dir" >&2
    exit 1
}

for archive in "${archives[@]}"; do
    "$spk" verify "$archive" >/dev/null
done

if gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
    echo "release already exists: $tag" >&2
    exit 1
fi

gh release create "$tag" --repo "$repo" --title "$tag" \
    --notes "Silen package release $tag" "${archives[@]}"

base="https://github.com/$repo/releases/download/$tag/"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
"$spk" index "$serial" "$base" "$key" "${archives[@]}" > "$tmp"
chmod 644 "$tmp"
mv "$tmp" "$index"
trap - EXIT

printf 'Published %d archives in %s\n' "${#archives[@]}" "$tag"
printf 'Signed index: %s\n' "$index"
printf 'Publish the index at the stable repository HTTPS URL; do not upload an unsigned index.\n'
