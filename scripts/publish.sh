#!/usr/bin/env bash
set -euo pipefail

if (( $# < 3 || $# > 4 )); then
    echo "Usage: scripts/publish.sh TAG KEY.pem SERIAL [RELEASE_DIR]" >&2
    exit 2
fi
tag=$1
key=$2
serial=$3
release_dir=${4:-out/release}
repo=${GH_REPO:-SilenLinux/packages}
spk=${SPK:-spk}

[[ $tag =~ ^packages-[0-9]{4}\.[0-9]{2}\.[0-9]{2}(\.[1-9][0-9]*)?$ && $serial =~ ^[1-9][0-9]{0,17}$ ]] ||
    { echo "Invalid package tag or serial" >&2; exit 1; }
[[ -f $key && ! -L $key && -O $key && $(stat -c %a "$key") == 600 ]] ||
    { echo "Use your own mode 600 signing key" >&2; exit 1; }

shopt -s nullglob
archives=("$release_dir"/*.spk)
(( ${#archives[@]} )) || { echo "No SPK archives found" >&2; exit 1; }
for archive in "${archives[@]}"; do
    "$spk" verify "$archive"
done

latest() {
    gh api "repos/$repo/releases/latest" --jq .tag_name
}
previous="$(latest)"
[[ $previous =~ ^index-([1-9][0-9]{0,17})$ ]] && (( serial > BASH_REMATCH[1] )) ||
    { echo "Expected a higher serial than the latest signed release" >&2; exit 1; }
mkdir -p out
work="$(mktemp -d out/publish-XXXXXXXX)"
gh release download "$previous" -R "$repo" -p index.signed -O "$work/previous"
if ! gh release view "$tag" -R "$repo" >/dev/null 2>&1; then
    gh release create "$tag" -R "$repo" --latest=false --title "Silen packages $tag" \
        --notes "Binary packages for Silen Linux" "${archives[@]}"
fi
"$spk" index "$serial" "https://github.com/$repo/releases/download/$tag/" "$key" \
    --previous "$work/previous" "${archives[@]}" > "$work/index.signed"
[[ $(latest) == "$previous" ]] || { echo "The repository changed. Retry with a fresh serial." >&2; exit 1; }
gh release create "index-$serial" -R "$repo" --latest --title "Silen rolling repository $serial" \
    --notes "Signed SPK index for the rolling x86_64 repository." "$work/index.signed"
curl -fsSL --proto '=https' --proto-redir '=https' --retry 2 \
    "https://github.com/$repo/releases/latest/download/index.signed" | cmp "$work/index.signed" -
