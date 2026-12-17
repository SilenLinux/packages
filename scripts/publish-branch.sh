#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo 'Usage: scripts/publish-branch.sh stage BRANCH SERIAL ASSET_TAG KEY.pem RELEASE_DIR [ASSET_LIST]' >&2
    echo '       scripts/publish-branch.sh promote BRANCH STAGING_DIR' >&2
    exit 2
}
(($# >= 2)) || usage
operation=$1
branch=$2
[[ $branch == main || $branch == testing ]] || usage
repo=${GH_REPO:-SilenLinux/packages}
spk=${SPK:-spk}
mkdir -p out
exec 9>out/publish-branch.lock
flock 9

latest_main() {
    gh api "repos/$repo/releases/latest" --jq .tag_name
}
latest_testing() {
    git ls-remote --heads "https://github.com/$repo.git" refs/heads/index-testing | cut -f1
}

case $operation in
stage)
    (($# == 6 || $# == 7)) || usage
    serial=$3
    tag=$4
    key=$5
    release_dir=$6
    [[ $serial =~ ^[1-9][0-9]{0,17}$ && $tag =~ ^packages-[0-9]{4}\.[0-9]{2}\.[0-9]{2}(\.[1-9][0-9]*)?$ ]] || usage
    [[ -f $key && ! -L $key && -O $key && $(stat -c %a "$key") == 600 ]] ||
        { echo 'Use your own mode 600 signing key' >&2; exit 1; }
    scratch=$(mktemp -d out/publish-branch-XXXXXXXX)
    main=$(latest_main)
    testing=$(latest_testing)
    gh release download "$main" -R "$repo" -p index.signed -O "$scratch/main.signed"
    args=(--complete)
    if [[ $branch == testing ]]; then
        args+=(--inherit-main "$scratch/main.signed")
        if [[ -n $testing ]]; then
            gh api "repos/$repo/contents/index.signed?ref=$testing" -H 'Accept: application/vnd.github.raw+json' > "$scratch/testing.signed"
            args+=(--previous "$scratch/testing.signed")
        fi
    else
        args+=(--previous "$scratch/main.signed")
    fi
    shopt -s nullglob
    [[ -d $release_dir ]] || { echo "Missing release directory $release_dir" >&2; exit 1; }
    archives=("$release_dir"/*.spk)
    if (($# == 7)); then
        args+=(--assets "$7")
    fi
    "$spk" index "$serial" "https://github.com/$repo/releases/download/$tag/" "$key" \
        "${args[@]}" "${archives[@]}" > "$scratch/index.signed"
    printf '%s\n' "$repo" "$branch" "$serial" "$main" "$testing" > "$scratch/state"
    printf '%s\n' "$scratch"
    ;;
promote)
    (($# == 3)) || usage
    scratch=$(realpath -e -- "$3")
    [[ -s $scratch/index.signed && -f $scratch/state ]] || usage
    mapfile -t state < "$scratch/state"
    [[ ${#state[@]} == 5 && ${state[0]} == "$repo" && ${state[1]} == "$branch" &&
       ${state[2]} =~ ^[1-9][0-9]{0,17}$ ]] || usage
    serial=${state[2]}
    [[ $(latest_main) == "${state[3]}" && $(latest_testing) == "${state[4]}" ]] ||
        { echo 'A repository branch changed. Stage again with a fresh serial.' >&2; exit 1; }
    if [[ $branch == main ]]; then
        gh release create "index-$serial" -R "$repo" --latest --title "Silen main index $serial" \
            --notes 'Signed SPK main inventory.' "$scratch/index.signed"
        curl -fsSL --retry 2 "https://github.com/$repo/releases/latest/download/index.signed" | cmp "$scratch/index.signed" -
    else
        remote="https://github.com/$repo.git"
        commit_dir=$(mktemp -d "$scratch/publish-XXXXXXXX")
        git -C "$commit_dir" init -q
        if [[ -n ${state[4]} ]]; then
            git -C "$commit_dir" fetch -q --depth=1 "$remote" "${state[4]}"
            git -C "$commit_dir" checkout -q --detach FETCH_HEAD
        fi
        install -m644 "$scratch/index.signed" "$commit_dir/index.signed"
        git -C "$commit_dir" add index.signed
        git -C "$commit_dir" commit -qm "Publish testing index $serial"
        git -C "$commit_dir" push \
            "$remote" HEAD:refs/heads/index-testing
    fi
    ;;
*) usage ;;
esac
