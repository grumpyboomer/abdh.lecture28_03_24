#!/usr/bin/env bash
# Publishes all 19 ready contributions from your own GitHub login (needs git and gh):
# forks 7 projects, pushes one branch per fix, and opens ONE pull request per project.
# The other branches wait on your forks. Safe to run again; nothing is merged.
# Run it from a clone of the lecture repo:
#   git show origin/claude/more-contributions:contributions-2/publish.sh | bash
set -uo pipefail

main() {
  local a=origin/claude/jolly-babbage-yxxvxo:contributions/ready
  local b=origin/claude/more-contributions:contributions-2/ready
  gh auth status >/dev/null 2>&1 || { echo "Run 'gh auth login' first." >&2; return 1; }
  git fetch -q origin || return 1
  lecture=$(git rev-parse --show-toplevel) || return 1
  me=$(gh api user --jq .login) || return 1
  mail="$(gh api user --jq .id)+$me@users.noreply.github.com"   # keeps your address private
  work=$(mktemp -d); report=$lecture/publish-report.md
  printf '| Change | Branch | Pull request |\n|---|---|---|\n' > "$report"

  # upstream, base branch, tested commit, then the changes: the first one gets the pull request
  project niklasf/python-chess main 6e2d4271ec44df9f131c8df2755fdb993a190b39 \
    $a/01-python-chess-pockets $a/02-python-chess-xboard $a/06-python-chess-mirror \
    $a/07-python-chess-exporter $a/12-python-chess-polyglot $a/13-python-chess-variation-index
  project lichess-org/berserk master 3d074f9bfccf7e861d2c5896fe891b65c818fd8c \
    $a/03-berserk-pgn-stream $a/05-berserk-game-phases $a/11-berserk-offsets
  project f1tenth/f1tenth_gym main 4fdb9c7e6fb7c701290f4dc18377d07c1681724f \
    $a/04-f1tenth_gym-lidar-origin $a/08-f1tenth_gym-env-snapshots $a/09-f1tenth_gym-body-size \
    $a/10-f1tenth_gym-map-images $a/14-f1tenth_gym-scan-tests
  project hardbyte/python-can main 9d22258277448bdfe2c22cdf46450e4cdf7221bf $b/01-python-can-sqlite-stop
  project scikit-rf/scikit-rf master 0200e87baabc37491b88e2b3dd106e34b29329d4 $b/02-scikit-rf-mdif-multiport
  project cantools/cantools master 01101903b2035e7139a9ab6275d8cda15a5eec6d \
    $b/03-cantools-sym-mux-ids $b/04-cantools-c-float16
  project pymodbus-dev/pymodbus dev 5257d76530a086c3dc20a91ac1043740e0a2c10e $b/05-pymodbus-readonly-coils
  echo; cat "$report"; echo; echo "Saved in $report"
}

row() { echo "| $1 | $2 | $3 |" >> "$report"; echo "$1: $2, $3"; }

project() {
  local up=$1 base=$2 tested=$3 repo=${1#*/} first=yes change; shift 3
  gh repo fork "$up" --clone=false >/dev/null 2>&1
  if ! [ "$(gh api "repos/$me/$repo" --jq .parent.full_name 2>/dev/null)" = "$up" ]; then
    row "$repo" "no fork" "failed: could not fork $up"; return
  fi
  if ! git clone -q -c core.autocrlf=false --filter=blob:none "https://github.com/$up.git" "$work/$repo"; then
    row "$repo" "none" "failed: could not clone"; return
  fi
  for change in "$@"; do publish "$change" "$first"; first=no; done
}

publish() {
  local change=$1 first=$2 name branch dir=$work/$repo files url title
  name=$(basename "$change"); branch=fix/${name#*-"$repo"-}
  git -C "$dir" config user.name "$me"; git -C "$dir" config user.email "$mail"
  git -C "$dir" switch -q --detach "origin/$base"
  if ! git -C "$lecture" show "$change.patch" | git -C "$dir" am -q -3 >/dev/null 2>&1; then
    git -C "$dir" am --abort 2>/dev/null
    row "$name" "none" "held: no longer applies to $up"; return
  fi
  git -C "$dir" commit -q --amend --no-edit --reset-author
  if git -C "$dir" ls-remote --exit-code "https://github.com/$me/$repo.git" "refs/heads/$branch" >/dev/null 2>&1; then
    :   # pushed by an earlier run: keep it
  else
    local try pushed=no
    for try in 1 2 3 4; do   # a new fork needs a moment before it accepts pushes
      git -C "$dir" -c credential.helper= -c credential.helper='!gh auth git-credential' \
        push -q "https://github.com/$me/$repo.git" "HEAD:refs/heads/$branch" && { pushed=yes; break; }
      sleep $((try * 5))
    done
    [ $pushed = yes ] || { row "$name" "none" "failed: push refused"; return; }
  fi
  local link="[$branch](https://github.com/$me/$repo/tree/$branch)"
  if [ "$first" = no ]; then row "$name" "$link" "waiting: one per project first"; return; fi

  url=$(gh pr list --repo "$up" --author "$me" --head "$branch" --state all --json url --jq '.[0].url // empty' 2>/dev/null)
  if [ -n "$url" ]; then row "$name" "$link" "$url"; return; fi
  files=$(git -C "$dir" diff --name-only HEAD~1)
  # shellcheck disable=SC2086
  if ! git -C "$dir" diff --quiet "$tested" HEAD~1 -- $files; then
    row "$name" "$link" "held: upstream changed the same files, test again"; return
  fi
  git -C "$lecture" show "$change.md" > "$work/body"
  title=$(head -n 1 "$work/body" | sed 's/^# //')
  tail -n +3 "$work/body" > "$work/body2"
  url=$(gh pr create --repo "$up" --base "$base" --head "$me:$branch" --title "$title" --body-file "$work/body2" 2>"$work/err")
  if [ -n "$url" ]; then row "$name" "$link" "$url"; else row "$name" "$link" "failed: $(tail -n 1 "$work/err")"; fi
}

main "$@" </dev/null
