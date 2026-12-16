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

if ! gh release view "$tag" -R "$repo" >/dev/null 2>&1; then
    gh release create "$tag" -R "$repo" --latest=false --title "Silen packages $tag" \
        --notes "Binary packages for Silen Linux" "${archives[@]}"
fi
exec "$(dirname -- "${BASH_SOURCE[0]}")/publish-branch.sh" stage main "$serial" "$tag" "$key" "$release_dir"
