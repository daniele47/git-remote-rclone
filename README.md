# git-remote-rclone

Allow using rclone as a git remote by "cheating" and doing all server operations locally, to then just sync the local server onto the rclone remote

# how to use

Just install `git-remote-rclone` script anywhere in PATH, and then use `rclone::RCLONE_REMOTE:PATH/TO/DIR` as the url. 
Git will just treat it as if it was a normal remote.

# how it works

The script is very simple and doesn't reimplement any git internals. It just uses a local directory as the actual server,
and then syncs that server with the rclone remote.

It also tracks the hash of all files in the repo to check file integrity and to overcome rclone checksum limitation of
not working universally across all backends. This allows partial transfers, as only files with different checksum will be copied.

It also uses very simple read-only and read-write lock directories on the remote to avoid race conditions.

As such the url will be a directory containing:
- `repo/`: 1-1 the git directory of the local server (kept at `.git/rclone`, to allow partial transfers across git operations)
- `hash` : a file that stores the hash of ALL files in the `repo` directory
- `lock/`: a directory where locks are going to be placed in whilst a git operation is running

# how to use

- create repository:
    - just `git push` and if repo doesn't exist, the script will prompt to create it

- delete repository:
    - no way to handle that via git, just manually run `rclone purge RCLONE_REMOTE:PATH/TO/DIR`
