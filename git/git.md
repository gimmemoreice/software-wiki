# Git cheat sheet

Git records versions of files in a repository. You can review changes, undo mistakes and share work through a remote host such as GitHub.

[Setup](#setup) · [Sparse checkout](#choose-files-with-sparse-checkout) · [Daily workflow](#daily-workflow) · [Branches](#branches) · [Undo changes](#undo-changes) · [Resync after a history rewrite](#resync-after-a-history-rewrite)

## How Git works

| Place | What happens there | Useful commands |
| --- | --- | --- |
| Working folder | You edit files on disk. | `git status`, `git diff` |
| Staging area | You choose exactly what goes into the next commit. | `git add`, `git diff --staged` |
| Local repository | Git saves the staged snapshot as a commit on your current branch. | `git commit`, `git log` |
| Remote repository | You share commits and retrieve changes from others. | `git push`, `git fetch`, `git pull` |

A **branch** points to a commit. **HEAD** usually points to your current branch. These examples use `main` for the local branch and `origin` for the remote. After a fetch, `origin/main` shows where the remote branch was when you fetched it.

## Setup

Set the name and email recorded in future commits on this computer. For GitHub privacy, replace the example email with the exact noreply address from [GitHub email settings](https://github.com/settings/emails). Omit `--global` inside a repository to set an override for just that project.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --show-origin --get user.email
```

### Clone an existing repository

Replace `OWNER` and `REPO` with the actual names. Cloning downloads the history and sets up `origin` automatically.

```bash
git clone https://github.com/OWNER/REPO.git
cd REPO
```

### Start a new repository

Run these commands in your project folder with an existing README and an empty remote repository. The first push sets the upstream branch for future pulls and pushes.

```bash
git init -b main
git add README.md
git commit -m "Initial commit"
git remote add origin https://github.com/OWNER/REPO.git
git push -u origin main
```

### Change the remote URL

If the repository moves, point `origin` at its new address.

```bash
git remote set-url origin https://github.com/OWNER/NEW-NAME.git
```

## Choose files with sparse checkout

Use sparse checkout to keep only the files you need in your working folder. `git pull` still updates the branch, including changes to excluded paths. In a normal clone, Git still downloads their contents. For a smaller initial download, use a partial clone as shown below.

Run the commands from the repository root. Commit or stash edits first. Changing the selection can remove tracked files from disk. The selection stays local to this working copy.

### Keep everything except one folder

In PowerShell, use single quotes to pass the patterns literally. On modern Git, `set` also enables sparse checkout.

```powershell
git sparse-checkout set --no-cone '/*' '!/projects/'
```

- `/*` includes everything under the repository root.
- `!/projects/` excludes the top-level `projects` folder. A nested folder such as `docs/projects` stays visible.

### Exclude a single file

Keep everything except the root-level `notes.txt` file.

```powershell
git sparse-checkout set --no-cone '/*' '!/notes.txt'
```

### Check the active selection

List the current rules. Each `set` replaces the previous selection, and future pulls respect the new rules.

```powershell
git sparse-checkout list
```

### Exclude folders at any depth

Use `**/` to match zero or more parent folders. This excludes `projects/`, `aftereffects/projects/` and `houdini/examples/projects/` while keeping the other files in those software folders.

```powershell
git sparse-checkout set --no-cone '/*' '!**/projects/'
```

### Exclude several folder names

To exclude multiple folder names at any depth, add one quoted pattern per name. Include all the exclusions you want in the same command because `set` replaces the previous rules.

```powershell
git sparse-checkout set --no-cone '/*' '!**/projects/' '!**/assets/'
```

These rules also apply to matching folders added in future pulls. The trailing slash limits each exclusion to directories, so files like `projects.md` stay visible.

### Include selected folders

For a directory list, use cone mode. This example keeps everything under `docs` and `scripts`, plus files at the repository root. For nested selections, Git also includes files directly inside each parent directory.

```powershell
git sparse-checkout set --cone docs scripts
```

### Reduce the initial download

When cloning from a server that supports partial clones, `--filter=blob:none` defers file contents until Git needs them. Start with root files, then select the folders you want. Git may download more contents later as you switch branches or inspect history.

```powershell
git clone --filter=blob:none --sparse https://github.com/OWNER/REPO.git
cd REPO
git sparse-checkout set --cone docs scripts
```

### Exclude folders before the first checkout

Use this for a fresh clone when you want everything except large folders named `projects`. Replace `OWNER`, `REPO` and `main` with the repository owner, name and default branch.

```powershell
git clone --filter=blob:none --no-checkout https://github.com/OWNER/REPO.git
cd REPO
git sparse-checkout set --no-cone '/*' '!**/projects/'
git checkout main
```

On a server that supports partial clones, `--filter=blob:none` downloads commit and directory information first. The `--no-checkout` flag gives you time to set the exclusions before Git requests file contents. The final checkout fetches the files needed for the selected paths.

The pattern `!**/projects/` excludes matching directories at every depth. To skip assets too, add `'!**/assets/'` to the same `set` command before checking out. Future pulls keep the selection, although inspecting excluded files in history can still download their contents.

### Restore all tracked files

Disable sparse checkout to bring back the full working folder at the current commit.

```powershell
git sparse-checkout disable
```

## Daily workflow

Start with a clean working folder. A fast-forward pull brings in new commits and stops if the two histories diverge.

```bash
git status
git pull --ff-only
```

### Review and publish changes

After editing, review the changes, stage the files you want and check the staged snapshot before publishing.

```bash
git diff
git add README.md
git diff --staged
git commit -m "Add installation instructions"
git push
```

### Stage selected edits

Choose individual changes for the next commit. If you edit a file again, stage any additional changes you want to include.

```bash
git add -p
```

### Inspect history

List recent commits, inspect the latest change, trace edits to the README and check the remote URLs.

```bash
git log --oneline --graph --decorate -15
git show HEAD
git log --oneline -- README.md
git remote -v
```

### Inspect a commit object

Git stores file contents as blobs and directory listings as trees. View the latest commit’s tree reference, parents, author and message.

```bash
git cat-file -p HEAD
```

## Branches

Create a branch for a change you want to review separately. Switching branches updates files in the same folder. Commit or stash edits first so they don’t carry over unexpectedly.

```bash
git switch -c update-docs
# Edit README.md and review your changes
git add README.md
git commit -m "Document configuration options"
git push -u origin update-docs
```

### Open a second working folder

Check out another existing branch in a separate folder while keeping this one open.

```bash
git worktree add ../other-folder branch-name
```

### Merge locally or open a pull request

Switch to the destination branch first. The merge updates local `main`. The push publishes it, and the last command deletes the local feature branch. The remote feature branch remains on the server.

```bash
git switch main
git pull --ff-only
git merge update-docs
git push
git branch -d update-docs
```

For a review on GitHub, open a pull request from `update-docs` into `main`. Review **Files changed**, then merge when ready. Switch back to `main` locally and run `git pull --ff-only`. If you lack write access, push to your fork and open the pull request from there.

### Resolve conflicts

If Git cannot combine edits automatically, run `git status` to find the affected files. For a text conflict, edit the marked section into the final version and remove the markers.

```text
    <<<<<<< HEAD
    Current version
    =======
    Incoming version
    >>>>>>> update-docs
```

Stage each resolved file with `git add`. Finish a merge with `git merge --continue` or a rebase with `git rebase --continue`. To cancel, use `git merge --abort` or `git rebase --abort` as appropriate.

## Undo changes

Choose the command that matches what you want to keep. Replace `COMMIT_ID` with an ID from `git log --oneline`.

| Goal | Command |
| --- | --- |
| Unstage a file and keep the edits | `git restore --staged README.md` |
| Discard unstaged edits to one file | `git restore README.md` |
| Correct the last unpublished commit message | `git commit --amend -m "New message"` |
| Undo a published commit with a new commit | `git revert COMMIT_ID` |
| Set aside tracked and untracked edits | `git stash push -u -m "Work in progress"` |
| Reapply the latest stash and keep the saved copy | `git stash apply` |

### Keep a file local

Add `/TODO.md` to the root `.gitignore` to ignore a local checklist at the repository root. If Git already tracks it, stop tracking it while keeping the file on disk.

```bash
git rm --cached TODO.md
git add .gitignore
git commit -m "Keep local checklist out of version control"
```

Earlier commits still contain the file. Check tracked paths with `git ls-files`.

## Troubleshooting a rejected push

Fetch first and inspect which commits are unique to each side. A `<` marks local commits and a `>` marks remote commits.

```bash
git fetch origin
git log --left-right --oneline HEAD...origin/main
```

If you are only behind, use `git pull --ff-only`. If both sides have new work with a shared history, you can replay your unpublished local commits with `git rebase origin/main`, then push. Confirm any unexpected history rewrite with the maintainer before proceeding.

## Resync after a history rewrite

Use this when someone deliberately replaced the history of `main`, for example by consolidating the whole repository into a new initial commit. Even if the files are identical, the old commits have different IDs. A normal pull may fail or bring the old history back through a merge.

**First, check that you’re on `main` in the right repository.** Fetching updates your view of the remote without changing your working files.

```bash
git status
git remote -v
git fetch origin
git log --oneline origin/main..HEAD
git diff --stat HEAD origin/main
```

The log may list the entire old history. Look for work you still need. The diff compares the two committed snapshots. An empty diff means their files match.

### Save local work

**Stop if you have work to save.** Commit or stash edits first. Copy important ignored files elsewhere because `git stash -u` excludes them. A local backup branch keeps the old commits available for recovery. Keep it local, especially after a privacy rewrite.

```bash
git branch backup-before-resync
```

### Reset the current branch

**Only run the reset when you want local `main` to match `origin/main` exactly.** It moves the current branch, discards staged and unstaged changes to tracked files, and can overwrite untracked or ignored files that block incoming paths.

```bash
git reset --hard origin/main
git status
git log -1 --oneline
```

### Recover a saved change

Verify the latest commit before resuming normal pulls and pushes. To recover a specific change, review it on your backup branch and replace `COMMIT_ID` with its ID.

```bash
git cherry-pick COMMIT_ID
```
