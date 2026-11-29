# git-remote-rclone

Allow using rclone as a git remote by "cheating" and doing all server operations locally, to then just sync the local server onto the rclone remote

## how to use

Just install `git-remote-rclone` script anywhere in PATH, and then use `rclone::RCLONE_REMOTE:PATH/TO/DIR` as the url. 
Git will now just treat rclone as if it was a normal git remote.

- create repository: just `git push` and if repo doesn't exist, the script will prompt to create it
- delete repository: no way to handle that via git, just manually run `rclone purge RCLONE_REMOTE:PATH/TO/DIR`
