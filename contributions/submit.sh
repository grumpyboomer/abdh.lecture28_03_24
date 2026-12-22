#!/usr/bin/env bash
# Submit ONE reviewed change upstream from your own fork. Opens the PR form in the
# browser, so nothing is posted until you press the button there.
# Usage: ./submit.sh ready/01-python-chess-pockets
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); arg=${1%.patch}; base=$here/${arg%.md}; name=$(basename "$base")
[ -f "$base.patch" ] && [ -f "$base.md" ] || { echo "no such change: $1" >&2; exit 1; }
case $name in
  *-python-chess-*) up=niklasf/python-chess; branch=main; tested=6e2d4271ec44df9f131c8df2755fdb993a190b39 ;;
  *-berserk-*) up=lichess-org/berserk; branch=master; tested=3d074f9bfccf7e861d2c5896fe891b65c818fd8c ;;
  *-f1tenth_gym-*) up=f1tenth/f1tenth_gym; branch=main; tested=4fdb9c7e6fb7c701290f4dc18377d07c1681724f ;;
esac
repo=${up#*/}; me=$(gh api user --jq .login); topic=fix/${name#*-"$repo"-}; dir=submit-$name
[ ! -e "$dir" ] || { echo "$dir already exists" >&2; exit 1; }
gh repo fork "$up" --clone=false
git clone "https://github.com/$up.git" "$dir"; cd "$dir"
[ "$(git rev-parse HEAD)" = "$tested" ] || echo "NOTE: upstream moved since testing. Re-run the tests before submitting."
git switch -c "$topic"; git am -3 "$base.patch"
git commit --amend --no-edit --reset-author   # you are the author of what you submit
git show
read -rp "Push $topic to $me/$repo and open the PR form? [y/N] " ok; [ "$ok" = y ] || exit 0
git push "https://github.com/$me/$repo.git" "$topic"
gh pr create --web --repo "$up" --base "$branch" --head "$me:$topic" \
  --title "$(head -1 "$base.md" | sed 's/^# //')" --body "$(tail -n +3 "$base.md")"
