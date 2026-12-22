#!/usr/bin/env bash
# Submit ONE reviewed change upstream from your own fork. Opens the PR form in the
# browser, so nothing is posted until you press the button there.
# Usage: ./submit.sh ready/01-python-can-sqlite-stop
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); arg=${1%.patch}; base=$here/${arg%.md}; name=$(basename "$base")
[ -f "$base.patch" ] && [ -f "$base.md" ] || { echo "no such change: $1" >&2; exit 1; }
case $name in
  *-python-can-*) up=hardbyte/python-can; branch=main; tested=9d22258277448bdfe2c22cdf46450e4cdf7221bf ;;
  *-scikit-rf-*) up=scikit-rf/scikit-rf; branch=master; tested=0200e87baabc37491b88e2b3dd106e34b29329d4 ;;
  *-cantools-*) up=cantools/cantools; branch=master; tested=01101903b2035e7139a9ab6275d8cda15a5eec6d ;;
  *-pymodbus-*) up=pymodbus-dev/pymodbus; branch=dev; tested=5257d76530a086c3dc20a91ac1043740e0a2c10e ;;
  *-trimesh-*) up=mikedh/trimesh; branch=main; tested=87548dfe8c31cc4d084ebb75873c43290f2bddf4 ;;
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
