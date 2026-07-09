#!/usr/bin/env bash
# ------------------------------------------------------------
# Simple update script for radstagmusic.com
# Run this ON THE VPS from inside the site's git checkout to
# pull the latest version live. Because the site is static and
# served straight from the repo folder, a pull is the deploy.
# ------------------------------------------------------------
set -euo pipefail

SITE_DIR="/var/www/radstagmusic.com/html"

echo "→ Updating Rad Stag site in $SITE_DIR"
cd "$SITE_DIR"

git fetch --quiet origin
git reset --hard origin/main

echo "→ Done. Live site is now at commit:"
git --no-pager log -1 --oneline

# Static site needs no service restart. Nginx keeps serving the
# same folder. (Reload only needed if you changed the nginx conf.)
