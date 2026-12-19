# Git cheat sheet

Notes from setting up `rhythm-to-mp3`. Commands are for PowerShell, but they are the same everywhere.

## 1. The mental model

Git saves snapshots of your project. There are four places things live:

| Place | What it is | Moves with |
|---|---|---|
| Working folder | the files you edit | your editor |
| Staging area | changes picked for the next snapshot | `git add` |
| Repository | saved history of snapshots (commits) | `git commit` |
| Remote | the copy on GitHub | `git push` / `git pull` |

Everything is local until you push.

## 2. The daily loop

```
git status                    # what changed?
git diff                      # see the exact edits
git add file.py               # stage one file (git add . = everything)
git commit -m "Say what changed"
git push
```

Write commit messages that describe the change ("Add usage examples to README"), not "update".

## 3. Looking back

```
git log --oneline             # list of commits
git show <id>                 # what one commit changed
git remote -v                 # where "origin" points
```

## 4. Undoing things

```
git restore file.py            # throw away uncommitted edits to a file
git restore --staged file.py   # unstage, keep the edits
git revert <id>                # new commit that undoes an old one (safe after pushing)
git commit --amend -m "msg"    # fix the LAST commit (only before pushing)
git stash                      # set uncommitted work aside; git stash pop brings it back
```

Remove a file from Git but keep it on disk: `git rm --cached file.png`

## 5. Branches

A branch lets you try something without touching `main`.

```
git switch -c new-idea         # create a branch and move to it
git switch main                # go back
git merge new-idea             # bring the branch into main
git branch -d new-idea         # delete a merged branch
```

### Does a branch make another folder? No.

You always work in the **same folder**. `git switch` rewrites the files in it to match the branch.

- **Commit first.** If you committed your edits on the branch, switching to `main` reverts the files and switching back restores them.
- **Uncommitted edits belong to no branch.** Git either carries them along to the other branch or refuses to switch. So commit (or `git stash`) before switching, and run `git status` to check where you are.
- **Different files per branch:** files and folders that exist only on one branch appear and disappear as you switch. Git removes folders that become empty.
- **Untracked/ignored files** (your PNGs, MP3s) are never touched by switching.
- **Name clash:** an untracked file with the same name as a tracked one on the target branch makes Git refuse to switch. Move or commit your file first.
- Editors with an open file that vanishes on switch will complain. Close or reload it.

Want two branches checked out at once? `git worktree add ../other-folder branch-name`

## 6. How Git stores things

Everything lives in the hidden `.git` folder.

- **Blobs:** file contents, compressed, named by a hash of the content.
- **Trees:** folder listings (filename → blob).
- **Commits:** a snapshot (one top-level tree) + author, message, pointer to the parent commit.

A commit is a full snapshot, but unchanged files are stored once and just referenced again. Git also packs similar versions as deltas, so history stays small.

A **branch** is a tiny file holding one commit hash. Creating one costs almost nothing. `git switch` reads that commit and rewrites only the files that differ, which is why it is instant.

Peek: `git cat-file -p HEAD` (don't edit anything inside `.git`).

## 7. Pull requests (PRs)

A PR is a proposal to merge one branch into another, with a review page.

```
git switch main
git pull
git switch -c fix-rest-detection
# edit, test
git add .
git commit -m "Improve sixteenth rest detection"
git push -u origin fix-rest-detection
```

1. On GitHub, click **Compare & pull request**, add a title and description, **Create pull request**.
2. Check **Files changed**. Comment on lines if you want.
3. **Merge pull request** (Squash and merge keeps history tidy).
4. Clean up locally:
   ```
   git switch main
   git pull
   git branch -d fix-rest-detection
   ```

Contributions from others: they **fork** your repo, push a branch to their copy, and open a PR back to yours.

### Merge conflicts

"This branch has conflicts" means the same lines changed on `main`.

```
git switch main && git pull
git switch fix-rest-detection
git merge main
```

Git marks the clash in the file:

```
<<<<<<< HEAD
your version
=======
their version
>>>>>>> main
```

Edit it into the version you want (delete the marker lines), then `git add .`, `git commit`, `git push`.

## 8. Setting up a repo (one time)

```
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

git init -b main
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/USERNAME/REPO.git
git push -u origin main
```

Renamed the repo on GitHub? `git remote set-url origin https://github.com/USERNAME/NEW-NAME.git`

## 9. Problems we hit

**Push rejected ("fetch first")**
The GitHub repo already had a commit (README/licence created on the website). Pull it in first:
```
git pull --rebase origin main
git push -u origin main
```
Rebase conflict you want to resolve in favour of your own files:
```
git checkout --theirs README.md .gitignore
git add README.md .gitignore
git rebase --continue
```
Avoid `git push --force` unless you are sure the remote has nothing you want.

**Unwanted file got committed (not yet pushed)**
```
git rm --cached the-file.png
git commit --amend -m "Initial commit"
git ls-files            # check what is tracked
```
A file in `.gitignore` is only ignored if it was never committed. Also make sure the file is named exactly `.gitignore` (a download may arrive as `_.gitignore`).

**Edited on GitHub's website?** Run `git pull` before your next local edit, or your next push is rejected.

## 10. Rules of thumb

- Pull before you start working.
- Commit small and often, with clear messages.
- Commit or stash before switching branches.
- Don't rewrite history (`--amend`, `--force`) once it is pushed.
- Use `.gitignore` for generated or copyrighted files (MP3s, WAVs, book scans).
- Run `git status` whenever you are unsure.
