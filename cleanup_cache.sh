#!/bin/bash
#
# This script is a very small utility to free up resources used by `git-remote-rclone` script.
# It finds all caches that script creates, and prompt to delete them based on a expiration days policy.
#
# Parameters:
# $1 <path>     [default=.]  : directory to search
# $2 y|n        [default=]   : what every deletion prompt should be autoanswered with
# $3 <integer>  [default=30] : how many days to consider a cache directory expired (set to 0 to delete everything)

set -euo pipefail

ROOT="${1:-.}"
AUTO_ANSWER="${2:-}"
EXPIRE_DAYS="${3:-30}"

mapfile -d '' -t rclone_dirs < <(find "$ROOT" -type d -iwholename '*/.git/rclone' -print0)

for rclone_dir in "${rclone_dirs[@]}"; do
    # log repo
    ((i = "${i:-0}" + 1))
    echo -e "\033[1;34m- ($i) Found repository at: '$(dirname "$(dirname "$rclone_dir")")':\033[0m"

    # clear files no matter what
    mapfile -d '' files < <(find "$rclone_dir" -mindepth 1 -maxdepth 1 -type f -print0)
    count=${#files[@]}
    if ((count > 0)); then
        rm -f -- "${files[@]}"
        echo "Deleted $count files from '$rclone_dir'"
    fi

    # prompt to delete directories
    mapfile -d '' -t rclone_cache_dirs < <(find "$rclone_dir" -mindepth 1 -maxdepth 1 -type d -print0)
    for rclone_cache_dir in "${rclone_cache_dirs[@]}"; do
        # skip not expired dirs
        if ((EXPIRE_DAYS != 0)) && (($(date +%s) - $(stat -c %Y -- "$rclone_cache_dir") < EXPIRE_DAYS * 86400)); then
            continue
        fi

        # skip dirs with lock
        if [[ -e "$rclone_cache_dir/lock.git-remote-rclone" ]]; then
            echo -e "\033[1;33mWARNING: Skipping '$rclone_cache_dir' as it is currently being worked on!\033[0m"
            continue
        fi

        echo -n "Delete '$rclone_cache_dir'? [y/N] "
        case "$AUTO_ANSWER" in
        y | n)
            echo "$AUTO_ANSWER"
            answer="$AUTO_ANSWER"
            ;;
        "")
            read -r answer </dev/tty || true
            ;;
        *)
            echo "Invalid autoanswer '$AUTO_ANSWER'"
            exit 1
            ;;
        esac
        if [[ "$answer" == "y" ]]; then
            rm -rf -- "$rclone_cache_dir"
        fi
    done

    # split repos
    echo -e "\033[90m--------------------------------------------------------------------------------\033[0m"
done
