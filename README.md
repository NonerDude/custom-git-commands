# Custom Git Commands

My git shortcuts, installed with one command (macOS, Linux, Git Bash on Windows):

```sh
curl -fsSL https://raw.githubusercontent.com/NonerDude/custom-git-commands/main/install.sh | bash
```

Safe to re-run. Adds aliases to your global git config and puts three small scripts in `~/.git-custom-commands`.

## Commands

| Command | What it does |
|---------|--------------|
| `git chf <part>` | Check out a branch by part of its name (local first, then remote). Lists the options if several match. |
| `git lbr [-r] [-u] [-n N]` | Last N (default 5) branches you checked out. `-r` reverse, `-u` no duplicates. |
| `git cu` | Print the current branch in color. |

## Aliases

| Alias | Runs |
|-------|------|
| `st` | `status` |
| `co` | `checkout` |
| `cp` | `cherry-pick` |
| `br` | `branch` |
| `cm` | `commit` |
| `cmm` | `commit -m` |
| `sh` | `stash` |
| `sha` | `stash push --staged` (git 2.35+) |
| `shapm` | `stash push --staged -m` |
| `git` | `git`, so `git git st` still works |
