#!/bin/bash
set -euo pipefail

deploy_path=/home1/amritalakhani/public_html
git_bin=/usr/local/cpanel/3rdparty/bin/git

if [[ ! -d "$deploy_path" ]]; then
  echo "Deployment directory does not exist: $deploy_path" >&2
  exit 1
fi
if [[ ! -x "$git_bin" ]]; then
  echo "Git is unavailable at $git_bin" >&2
  exit 1
fi

while IFS= read -r -d '' file; do
  case "$file" in
    .cpanel.yml|deploy.sh) continue ;;
  esac

  destination="$deploy_path/$file"
  if [[ ! -f "$destination" ]] || ! /usr/bin/cmp -s -- "$file" "$destination"; then
    /bin/mkdir -p -- "$(/usr/bin/dirname -- "$destination")"
    /bin/cp -p -- "$file" "$destination"
    echo "Deployed: $file"
  fi
done < <("$git_bin" ls-files -z)
