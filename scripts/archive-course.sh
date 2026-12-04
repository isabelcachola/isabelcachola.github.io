#!/usr/bin/env bash
# Archive a finished course: its schedule and syllabus stay on the site, and
# its lecture files move into one zip attached to a GitHub Release.
#
# Usage: scripts/archive-course.sh <course-slug> <files-dir> [--dry-run]
#   course-slug  name of the data file in _data/courses/, without .yml
#   files-dir    the course's folder under files/, e.g. files/teaching/2026-fall/cosc3337
#
# What it does (see REDESIGN_PLAN.md section 7):
#   1. zips <files-dir>, plus a copy of the syllabus and a README.txt
#   2. creates the release course-<slug> and uploads the zip (needs `gh`)
#   3. deletes <files-dir> from the site, keeping the syllabus PDF
#   4. adds archived / archive_zip / archive_size to the course's data file
# It does not commit. Review the changes, then commit and open a pull request;
# the check workflow confirms nothing still links to the removed files.
#
# Archive no sooner than one full term after the course ends: direct links to
# the removed files (from Canvas or email) will stop working.

set -euo pipefail

slug="${1:-}"; dir="${2:-}"; mode="${3:-}"
if [[ -z "$slug" || -z "$dir" ]]; then
  sed -n '2,20p' "$0"; exit 1
fi
dry_run=false; [[ "$mode" == "--dry-run" ]] && dry_run=true

root="$(git rev-parse --show-toplevel)"
cd "$root"
data="_data/courses/$slug.yml"
dir="${dir%/}"
[[ -f "$data" ]] || { echo "No data file: $data" >&2; exit 1; }
[[ -d "$dir" ]]  || { echo "No folder: $dir" >&2; exit 1; }
grep -q '^archived: *true' "$data" && { echo "$slug is already archived." >&2; exit 1; }

field() { sed -n "s/^$1: *//p" "$data" | head -1 | sed 's/^"\(.*\)"$/\1/'; }
title="$(field title)"; term="$(field term_label)"
syllabus="$(field syllabus)"; syllabus="${syllabus%% #*}"; syllabus="${syllabus#/}"
repo="$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo isabelcachola/isabelcachola.github.io)"
tag="course-$slug"

work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
mkdir "$work/$slug"
cp -R "$dir"/. "$work/$slug/"
if [[ -n "$syllabus" && -f "$syllabus" ]]; then cp "$syllabus" "$work/$slug/"; fi
cat > "$work/$slug/README.txt" <<TXT
$title ($term)
Course materials archived from https://isabelcachola.com.
The course page with its schedule and syllabus stays on the site.
TXT
( cd "$work" && zip -qr "$slug.zip" "$slug" )
size="$(du -k "$work/$slug.zip" | awk '{ printf "%.1f MB", $1/1024 }')"
url="https://github.com/$repo/releases/download/$tag/$slug.zip"

echo "Course:   $title ($term)"
echo "Zip:      $slug.zip, $size"
echo "Release:  $tag on $repo"
echo "Removes:  $dir (keeps ${syllabus:-no syllabus})"
if $dry_run; then
  echo; echo "Dry run: nothing uploaded, deleted or edited. Zip contents:"
  unzip -l "$work/$slug.zip"
  exit 0
fi

gh release create "$tag" "$work/$slug.zip" --repo "$repo" \
  --title "$title ($term): course materials" \
  --notes "Archived lecture materials for $title, $term. The course page stays on the site."

keep=""
if [[ -n "$syllabus" && "$syllabus" == "$dir"/* ]]; then
  keep="$work/keep-syllabus"; cp "$syllabus" "$keep"
fi
git rm -rq "$dir"
if [[ -n "$keep" ]]; then mkdir -p "$(dirname "$syllabus")"; cp "$keep" "$syllabus"; git add "$syllabus"; fi

printf '\n# Archived %s: lecture files moved to a release.\narchived: true\narchive_zip: %s\narchive_size: %s\n' \
  "$(date +%Y-%m-%d)" "$url" "$size" >> "$data"

echo; echo "Done. Review with \`git status\` and \`git diff\`, then commit and open a pull request."
