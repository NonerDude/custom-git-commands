#!/bin/bash
# Installs custom git commands and aliases (global git config).
# Usage: curl -fsSL https://raw.githubusercontent.com/NonerDude/custom-git-commands/main/install.sh | bash
# Safe to re-run. Works on macOS, Linux and Git Bash on Windows.
set -euo pipefail

DIR="$HOME/.git-custom-commands"
mkdir -p "$DIR"

cat > "$DIR/fast-checkout.sh" <<'EOF'
#!/bin/bash
# Check out a branch by part of its name: local branches first, then remote ones.

BRANCH_PATTERN=$1

yellow="\033[0;33m"
cyan="\033[0;36m"
no_color="\033[0m"

if [ -z "$BRANCH_PATTERN" ]; then
  printf '%b\n' "${yellow}Please provide a branch sub-string${no_color}"
  exit 1
fi

if git checkout "$BRANCH_PATTERN" 2>/dev/null; then
  exit
fi

printf '%b\n' "Could not checkout to given branch name,\n${cyan}Searching a branch name with given string${no_color}"
MATCHING_BRANCHES=$(git branch --format="%(refname:short)" | grep -i -- "$BRANCH_PATTERN" | xargs echo)

if [ -z "$MATCHING_BRANCHES" ]; then
  printf '%b\n' "Could not find a local branch name with given string,\n${cyan}Searching a branch name with given string in ${yellow}remote branches${no_color}"
  MATCHING_BRANCHES=$(git branch --remote --format="%(refname:short)" | grep -v -- "->" | sed "s/^origin\///" | grep -v "^origin$" | grep -i -- "$BRANCH_PATTERN" | xargs echo)
fi

if [ -z "$MATCHING_BRANCHES" ]; then
  printf '%b\n' "${yellow}No matching branch found${no_color}"
  exit 1
elif [ "$MATCHING_BRANCHES" != "${MATCHING_BRANCHES// /}" ]; then
  printf '%b\n' "${yellow}Multiple matching branches found${no_color}:"
  printf '%s\n' $MATCHING_BRANCHES
  exit 1
else
  git checkout "$MATCHING_BRANCHES"
fi
EOF

cat > "$DIR/last-branches.sh" <<'EOF'
#!/bin/bash
# Show the branches you checked out most recently.
#   -r  reverse the order   -u  remove duplicates   -n <number>  how many (default 5)

dedupe=0
reverse=0
count=5

while getopts "run:" opt; do
  case $opt in
    r) reverse=1;;
    u) dedupe=1;;
    n) count=$OPTARG;;
    *) echo "usage: git lbr [-r] [-u] [-n count]" >&2; exit 1;;
  esac
done

git reflog \
  | grep -E "checkout: moving from" \
  | sed -E "s/.*checkout: moving from [^ ]+ to ([^ ]+).*/\1/" \
  | { if [ "$dedupe" = 1 ]; then awk '!seen[$0]++'; else cat; fi; } \
  | head -n "$count" \
  | { if [ "$reverse" = 1 ]; then awk '{a[NR]=$0} END {for (i = NR; i > 0; i--) print a[i]}'; else cat; fi; }
EOF

cat > "$DIR/current-branch.sh" <<'EOF'
#!/bin/bash
# Print the current branch name in cyan.

printf '\033[0;36m%s\033[0m\n' "$(git rev-parse --abbrev-ref HEAD)"
EOF

# Commands
git config --global alias.chf '!bash "$HOME/.git-custom-commands/fast-checkout.sh"'
git config --global alias.lbr '!bash "$HOME/.git-custom-commands/last-branches.sh"'
git config --global alias.cu  '!bash "$HOME/.git-custom-commands/current-branch.sh"'

# Simple aliases
git config --global alias.st    'status'
git config --global alias.co    'checkout'
git config --global alias.cp    'cherry-pick'
git config --global alias.br    'branch'
git config --global alias.cm    'commit'
git config --global alias.cmm   'commit -m'
git config --global alias.sh    'stash'
git config --global alias.sha   'stash push --staged'
git config --global alias.shapm 'stash push --staged -m'
git config --global alias.git   '!git'

echo "Installed. Try: git cu, git lbr, git chf <part-of-branch>, git st"
