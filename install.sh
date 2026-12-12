#!/bin/bash

### WRAPPER BASH SCRIPT TO INSTALL GIT-REMOTE-RCLONE FOR USER ###
#
# This script will install the script at ~/.local/bin/git-remote-rclone, which should put in PATH
#
# Environment variables:
# - XDG_BIN_HOME=<PATH> : specify a different location where to install the binary to
#  <<< possible exclusive actions >>>
#   - UNINSTALL=        : uninstall the script
#   - INSTALL=          : install the script

set -e

# local paths
LOCAL_BIN_PATH_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
LOCAL_BIN_PATH="$LOCAL_BIN_PATH_DIR/git-remote-rclone"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)"
SCRIPT_PATH="$SCRIPT_DIR/git-remote-rclone"

# update/uninstall
if [[ -v UNINSTALL ]]; then
    # uninstall operations
    if [[ ! -f "$LOCAL_BIN_PATH" ]]; then
        echo "- Git-remote-rclone was already uninstalled!"
    else
        echo "- Uninstalling git-remote-rclone..."
        rm "$LOCAL_BIN_PATH"
        rmdir "$LOCAL_BIN_PATH_DIR" || true
        echo "- Git-remote-rclone was succesfully uninstalled!"
    fi
    exit 0
else
    if cmp -s "$SCRIPT_PATH" "$LOCAL_BIN_PATH" &>/dev/null; then
        echo "- Script was already installed!"
    else
        echo "- Installing git-remote-rclone..."
        rm -f "$LOCAL_BIN_PATH"
        mkdir -p "$LOCAL_BIN_PATH_DIR"
        cp "$SCRIPT_PATH" "$LOCAL_BIN_PATH"
        echo "- Git-remote-rclone was succesfully installed!"
    fi
fi
