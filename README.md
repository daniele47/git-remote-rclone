# git-remote-rclone

Allow using rclone as a git remote by "cheating" and doing all server operations locally, to then just sync the local server onto the rclone remote

### a note about script performance

THIS SCRIPT IS NOTICEABLY SLOWER THEN ACTUAL GIT REMOTES!

This is because all operations have to happen locally, without any cooperation from the server. 
As such, the client needs to validate the remote url is valid, it needs to acquire a lock on the remote (done via rclone `mkdir` + `ls` commands),
and only if it acquires the lock, can it actually update the local server with the one on the remote, and then eventually push to the remote if needed.

This means 4 rclone operations ALWAYS (1 to validate, 2 to acquire a lock, 1 to eventually release said lock), and then between 1 or 3 more sync/copy
operations depending on if there is anything to actually update. A total between 5 and 7 rclone operations!

Although this has now been mitigated in the happy case where the local version and the remote version are already the same, via the introduction of a
second hash file that will be downloaded skipping all locks. So now in the happy case, a single rclone operation is required!

### a note about storage cost

EVERY NEW REMOTE HAS ITS OWN LOCALLY CACHED REPO. 

This means that if a repository has 2 rclone remote, this will be around 2x the size of the .git folder in storage cost!
This is unavoidable, as this is what allows partial transfers to functions in the first place!

## how to use

Just install `git-remote-rclone` script anywhere in PATH, and then use `rclone::RCLONE_REMOTE:PATH/TO/DIR` as the url. 
Git will just treat it as if it was a normal remote.

- create repository: just `git push` and if repo doesn't exist, the script will prompt to create it
- delete repository: no way to handle that via git, just manually run `rclone purge RCLONE_REMOTE:PATH/TO/DIR`

## how it works

The script is very simple and doesn't reimplement any git internals. It just uses a local directory as the actual server,
and then syncs that server with the rclone remote.

It also tracks the hash of all files in the repo to check file integrity and to overcome rclone checksum limitation of
not working universally across all backends. This allows partial transfers, as only files with different checksum will be copied.

It also uses very simple read-only and read-write lock directories on the remote to avoid race conditions.

To speed things up in the happy case where no modifications where made, a second hash file has been introduced. This contains the hash of the
actual hash file, and will be downloaded first, WITHOUT acquiring any locks, and will be used ONLY to test if anything changed relative to current repo!

As such the url will be a directory containing:
- `repo/`: 1-1 the git directory of the local server (kept at `.git/rclone`, to allow partial transfers across git operations)
- `lock/`: a directory where locks are going to be placed in whilst a git operation is running
- `hash` : a file that stores the hash of ALL files in the `repo` directory
- `hash2`: a file that stores the hash of the `hash` file

Locally, instead the following files are mantained at `.git/rclone/`:
- `repo/`: the actual server git talks to
- `log/` : contains various logs for MOST RECENT git operation only. Useful, for example, to see what files where synced to/from the remote
- `lock/`: lock to allow a single git operation at a time. It should never be present outside of when the script is running
- `hash` : used to sync hash to the remote, will be deleted after the program quits
- `hash2`: a file that stores the hash of the `hash` file
