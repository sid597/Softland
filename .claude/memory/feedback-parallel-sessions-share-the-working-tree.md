---
name: parallel-sessions-share-the-working-tree
description: "Parallel sessions commit in /mnt/data/projects/Softland on main; stage named paths only, and use git hash-object + update-index when a file holds another session's uncommitted lines"
metadata:
  node_type: memory
  type: feedback
---

Several sessions work in `/mnt/data/projects/Softland` on `main` at once.

- Before each commit, run `git log --oneline -3` and `git status --short`. Stage named paths only — never `git add -A` or a folder another session may be editing.
- **Staging only your hunks when a file also holds another session's uncommitted lines:** apply your scripted replacements to `git show HEAD:<file>` to produce `<head-plus-mine>`, then:
  ```sh
  blob=$(git hash-object -w --path=<file> <head-plus-mine>)
  git update-index --cacheinfo 100644,"$blob",<file>
  ```
  Verify `git diff --cached -- <file>` holds only your hunks and `git diff -- <file>` holds only theirs before committing.
