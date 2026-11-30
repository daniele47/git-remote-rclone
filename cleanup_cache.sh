#!/bin/bash
#
# This script is a very small utility to free up resources used by `git-remote-rclone` script.
# It finds all caches that script creates, and prompt to delete them based on a expiration days policy.
#
# Parameters:
# $1 <path>     [default=.]     : directory to search
# $2 <integer>  [default=30]    : how many days to consider a cache directory expired (set to 0 to delete everything)

set -euo pipefail

ROOT="${1:-.}"
EXPIRE_DAYS="${2:-30}"

find "$ROOT" -type d -iwholename '*/.git/rclone' -print | while read -r rclone_dir; do
    echo "$rclone_dir"
done
