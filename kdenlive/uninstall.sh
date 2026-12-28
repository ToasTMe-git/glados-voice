#!/usr/bin/env bash
# Remove the GLaDOS Kdenlive add-on from the current user's Kdenlive data dir.
set -euo pipefail

KDENLIVE_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/kdenlive"
EFFECT_DIR="$KDENLIVE_DATA/effect-templates"
CONFIG="$KDENLIVE_DATA/clipjobsettings.rc"

rm -f "$EFFECT_DIR/glados_portal.xml" "$EFFECT_DIR/glados_heavy.xml"

if [[ -f "$CONFIG" ]] && command -v kwriteconfig6 >/dev/null 2>&1; then
    for group in Ids Binary Parameters Output FolderUse FolderName EnabledTypes; do
        for key in glados_portal glados_heavy; do
            kwriteconfig6 --file "$CONFIG" --group "$group" --key "$key" --delete 2>/dev/null || true
        done
    done
    # Remove the file if no user clip jobs remain
    if [[ -f "$CONFIG" ]] && ! grep -qE '^\[?[^#[:space:]]' "$CONFIG"; then
        rm -f "$CONFIG"
    fi
fi

echo "Removed GLaDOS Kdenlive add-on. Restart Kdenlive to apply the changes."
