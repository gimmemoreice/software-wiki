# Git Cheat Sheet

[Overview](#overview) · [Setup](#setup) · [Daily workflow](#daily-workflow) · [Branches](#branches) · [Sparse checkout](#sparse-checkout) · [Undo changes](#undo-changes) · [Troubleshooting](#troubleshooting)

## Overview

Git records versions of files in a repository. You can review changes, undo mistakes and share work through a remote host such as GitHub.

| Place | What happens there | Useful commands |
| --- | --- | --- |
| Working folder | You edit files on disk. | `git status`, `git diff` |
| Staging area | You choose exactly what goes into the next commit. | `git add`, `git diff --staged` |
| Local repository | Git saves the staged snapshot as a commit on your current branch. | `git commit`, `git log` |
| Remote repository | You share commits and retrieve changes from others. | `git push`, `git fetch`, `git pull` |

A **branch** points to a commit. **HEAD** usually points to your current branch. These examples use `main` for the local branch and `origin` for the remote. After a fetch, `origin/main` shows where the remote branch was when you fetched it.

## Setup

### Configure your identity

Set the name and email recorded in future commits on this computer. For GitHub privacy, replace the example email with the exact noreply address from [GitHub email settings](https://github.com/settings/emails). Omit `--global` inside a repository to set an override for just that project.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --show-origin --get user.email
```

### Create or clone a repository

Choose one starting point. Replace `OWNER` and `REPO` with the repository owner and name.

**Clone an existing repository**

Git downloads the history and sets up `origin` automatically.

```bash
git clone https://github.com/OWNER/REPO.git
cd REPO
```

**Start a new repository**

Run these commands in your project folder with an existing README and an empty remote repository. The first push sets the upstream branch for future pulls and pushes.

```bash
git init -b main
git add README.md
git commit -m "Initial commit"
git remote add origin https://github.com/OWNER/REPO.git
git push -u origin main
```

### Manage remotes

**Check remote URLs**

List the fetch and push URLs for each remote.

```bash
git remote -v
```

**Change the remote URL**

If the repository moves, point `origin` at its new address.

```bash
git remote set-url origin https://github.com/OWNER/NEW-NAME.git
```

## Daily workflow

### Pull the latest changes

Check the working folder with `git status` first. If it’s clean, pull the latest commits. Git stops if the branches have diverged.

```bash
git status
git pull --ff-only
```

### Review and publish changes

Review unstaged edits to tracked files.

```bash
git diff
```

**Choose one staging method.** If you edit a file again, stage any additional changes you want to include.

**Stage an entire file**

Replace `README.md` with the path you want to include.

```bash
git add README.md
```

**Stage selected edits**

Review changes one at a time and choose which to include.

```bash
git add -p
```

**Check the staged changes** before committing.

```bash
git diff --staged
```

**Commit and push**

Replace the example message with a description of your changes. Push once the commit succeeds.

```bash
git commit -m "Add installation instructions"
git push
```

### Inspect history and commits

**Recent history**

Show the last 15 commits as a graph with branch and tag names.

```bash
git log --oneline --graph --decorate -15
```

**Latest commit**

Show the message and changes at `HEAD`.

```bash
git show HEAD
```

**File history**

List commits that affected `README.md`.

```bash
git log --oneline -- README.md
```

**Commit object**

Inspect the tree reference, parents, author and message at `HEAD`.

```bash
git cat-file -p HEAD
```

## Branches

### Create and publish a branch

Create a branch for a change you want to review separately. Switching branches updates files in the same folder. Commit or stash edits first so they don’t carry over unexpectedly.

```bash
git switch -c update-docs
# Edit README.md and review your changes
git add README.md
git commit -m "Document configuration options"
git push -u origin update-docs
```

### Merge a branch

Choose one way to bring `update-docs` into `main`.

**Merge locally**

Switch to the destination branch first. The merge updates local `main`. The push publishes it, and the last command deletes the local feature branch. The remote feature branch remains on the server.

```bash
git switch main
git pull --ff-only
git merge update-docs
git push
git branch -d update-docs
```

**Open a pull request**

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

### Open a second working folder

Check out another existing branch in a separate folder while keeping this one open.

```bash
git worktree add ../other-folder branch-name
```

## Sparse checkout

Sparse checkout controls which tracked files appear in your working folder. Pulls still update the whole branch. A normal clone downloads all file contents. To reduce the initial download, see [Clone with sparse checkout](#clone-with-sparse-checkout).

For an existing repository, run these PowerShell examples from its root. **Commit or stash edits first.** Changing the selection can remove tracked files from disk. Each `set` replaces the previous rules in this working copy.

### Exclude files and folders

Choose one example. Single quotes keep PowerShell from interpreting the patterns. A trailing slash restricts a match to directories.

| Pattern | Meaning |
| --- | --- |
| `/*` | Start by including everything at the root |
| `!/projects/` | Exclude only the root `projects` folder |
| `!/notes.txt` | Exclude only the root `notes.txt` file |
| `!**/projects/` | Exclude `projects` folders at any depth |
| `!**/assets/` | Exclude `assets` folders at any depth |

**One root folder**

Keep nested folders such as `docs/projects`.

```powershell
git sparse-checkout set --no-cone '/*' '!/projects/'
```

**One root file**

Keep everything except `notes.txt` at the root.

```powershell
git sparse-checkout set --no-cone '/*' '!/notes.txt'
```

**One folder name at any depth**

Skip `projects` at the root and inside every software folder.

```powershell
git sparse-checkout set --no-cone '/*' '!**/projects/'
```

**Multiple folder names**

Include all exclusions in the same command. The rules also cover matching folders added in future pulls.

```powershell
git sparse-checkout set --no-cone '/*' '!**/projects/' '!**/assets/'
```

### Include selected folders

Cone mode keeps `docs`, `scripts` and files at the root. For nested selections, Git also keeps files directly inside each parent directory.

```powershell
git sparse-checkout set --cone docs scripts
```

### Manage sparse checkout

**Check the active selection**

List the current rules without changing them.

```powershell
git sparse-checkout list
```

**Restore all tracked files**

Disable sparse checkout to bring back the full working folder at the current commit.

```powershell
git sparse-checkout disable
```

### Clone with sparse checkout

Choose one example for a fresh clone. Replace `OWNER`, `REPO` and, where applicable, `main`. On servers that support partial clones, `--filter=blob:none` defers downloading file contents until Git needs them. Switching branches or inspecting history may fetch more files later.

**Include selected folders**

Start with root files, then fetch the contents of `docs` and `scripts`.

```powershell
git clone --filter=blob:none --sparse https://github.com/OWNER/REPO.git
cd REPO
git sparse-checkout set --cone docs scripts
```

**Exclude folders before the first checkout**

Use `--no-checkout` to set exclusions before Git populates the working folder. This skips `projects` at every depth. To skip `assets` too, add `'!**/assets/'` to the same `set` command. Future pulls keep the selection.

```powershell
git clone --filter=blob:none --no-checkout https://github.com/OWNER/REPO.git
cd REPO
git sparse-checkout set --no-cone '/*' '!**/projects/'
git checkout main
```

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

## Troubleshooting

[Local changes blocking a pull](#when-local-changes-block-a-pull) · [Restore vs. hard reset](#restore-and-pull-or-reset-to-the-remote) · [Rejected push](#troubleshoot-a-rejected-push) · [History rewrite](#resync-after-a-history-rewrite)

### When local changes block a pull

If Git says your local changes “would be overwritten by merge”, it stopped to protect your edits. From the repository root, review both staged and unstaged changes before choosing one option.

```bash
git status
git diff
git diff --staged
```

**Keep your changes**

Save your edits, including untracked files, in a stash. Once Git confirms it saved the stash, pull the updates.

```bash
git stash push -u -m "Local changes before pull"
git pull --ff-only
```

After a successful pull, reapply your edits. If files changed or moved upstream, resolve any conflicts and check the result with `git status`. The stash stays available until you remove it with `git stash drop`.

```bash
git stash apply
```

**Discard changes to specific files**

Replace `README.md` with the tracked paths Git listed, separated by spaces. Quote paths containing spaces. **This permanently discards staged and unstaged edits to those files.** Other files keep their local edits.

```bash
git restore --source=HEAD --staged --worktree -- README.md
git pull --ff-only
```

**Discard all changes to tracked files**

Run this from the repository root so `.` covers every folder. **This discards all staged and unstaged edits, including newly staged files.** It keeps local commits and normally leaves untracked and ignored files alone. Back up anything you need first.

```bash
git restore --source=HEAD --staged --worktree -- .
git pull --ff-only
```

### Restore and pull or reset to the remote?

Use **restore and pull** when unwanted edits block an update and you want to keep your commits. The restore runs first, so those edits are gone even if the pull fails.

Use **fetch and hard reset** only when you want local `main` to point to the same commit as `origin/main`, for example after a confirmed history rewrite. [Check the branch and back up local work](#resync-after-a-history-rewrite) before resetting.

| What happens? | Restore all tracked files, then `git pull --ff-only` | `git fetch origin`, then `git reset --hard origin/main` |
| --- | --- | --- |
| Staged and unstaged edits to tracked files | Discarded | Discarded |
| Local-only commits | Stay on the current branch | Removed from the current branch |
| Local and remote histories have diverged | Pull stops | Reset moves the branch to the fetched commit |
| Local branch is ahead of the remote | Stays ahead | Moves back to the fetched commit |
| Untracked and ignored files | Usually remain. A conflicting untracked file can block the pull. | Usually remain. The reset can overwrite or delete files in the way. |

### Troubleshoot a rejected push

Fetch first and inspect which commits are unique to each side. A `<` marks local commits and a `>` marks remote commits.

```bash
git fetch origin
git log --left-right --oneline HEAD...origin/main
```

If you are only behind, use `git pull --ff-only`. If both sides have new work with a shared history, you can replay your unpublished local commits with `git rebase origin/main`, then push. Confirm any unexpected history rewrite with the maintainer before proceeding.

### Resync after a history rewrite

Use this when someone deliberately replaced the history of `main`, for example by consolidating the whole repository into a new initial commit. Even if the files are identical, the old commits have different IDs. A normal pull may fail or bring the old history back through a merge.

#### Check the repository

**First, check that you’re on `main` in the right repository.** Fetching updates your view of the remote without changing your working files.

```bash
git status
git remote -v
git fetch origin
git log --oneline origin/main..HEAD
git diff --stat HEAD origin/main
```

The log may list the entire old history. Look for work you still need. The diff compares the two committed snapshots. An empty diff means their files match.

#### Save local work

**Stop if you have work to save.** Commit or stash edits first. Copy important ignored files elsewhere because `git stash -u` excludes them. A local backup branch keeps the old commits available for recovery. Keep it local, especially after a privacy rewrite.

```bash
git branch backup-before-resync
```

#### Reset the current branch

**Only run the reset when you want local `main` to match `origin/main` exactly.** It moves the current branch, discards staged and unstaged changes to tracked files, and can overwrite untracked or ignored files that block incoming paths.

```bash
git reset --hard origin/main
git status
git log -1 --oneline
```

#### Recover a saved change

Verify the latest commit before resuming normal pulls and pushes. To recover a specific change, review it on your backup branch and replace `COMMIT_ID` with its ID.

```bash
git cherry-pick COMMIT_ID
```
