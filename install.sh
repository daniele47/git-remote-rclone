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
#   - UPDATE=           : uninstall and then reinstall the script
#   - DEBUG=            : install the script via symlink

set -e

# local paths
LOCAL_BIN_PATH_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
LOCAL_BIN_PATH="$LOCAL_BIN_PATH_DIR/git-remote-rclone"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)"
SCRIPT_PATH="$SCRIPT_DIR/git-remote-rclone"

# update/uninstall
if [[ -v UNINSTALL || -v UPDATE ]]; then
    # uninstall operations
    if [[ ! -f "$LOCAL_BIN_PATH" ]]; then
        echo "- Git-remote-rclone was already uninstalled!"
    else
        rm "$LOCAL_BIN_PATH"
        rmdir "$LOCAL_BIN_PATH_DIR" 2>/dev/null || true
        echo "- Git-remote-rclone was succesfully uninstalled!"
    fi
fi
if [[ -v DEBUG ]]; then
    # install as symlink operations
    mkdir -p "$LOCAL_BIN_PATH_DIR"
    if [ -L "$LOCAL_BIN_PATH" ] && [ "$(readlink "$LOCAL_BIN_PATH")" == "$SCRIPT_PATH" ]; then
        echo "- Git-remote-rclone was already installed as a symlink!"
    else
        ln -sfn "$SCRIPT_PATH" "$LOCAL_BIN_PATH"
        echo "- Git-remote-rclone was succesfully installed as a symlink!"
    fi
elif [[ -v INSTALL || -v UPDATE || ! -v UNINSTALL ]]; then
    # install operations
    if ! [ -L "$LOCAL_BIN_PATH" ] && cmp -s "$SCRIPT_PATH" "$LOCAL_BIN_PATH" &>/dev/null; then
        echo "- Script was already installed!"
    else
        rm -f "$LOCAL_BIN_PATH"
        mkdir -p "$LOCAL_BIN_PATH_DIR"
        cp "$SCRIPT_PATH" "$LOCAL_BIN_PATH"
        echo "- Git-remote-rclone was succesfully installed!"
    fi
fi
