#!/bin/sh
# Minimal SSH-over-adb prompt stability fix. Keeps the Kali theme.
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
ZRC=/root/.zshrc
SKEL=/etc/skel/.zshrc
MARKER="# NH-SSH-FIX"

# Restore from Kali default if previous patch truncated it or already ran.
if [ ! -s "$ZRC" ] || grep -q "$MARKER" "$ZRC" 2>/dev/null; then
  cp "$SKEL" "$ZRC"
fi

cp "$ZRC" "$ZRC.bak-nhssh"
TMP="$ZRC.nhssh.tmp"
{
  echo "$MARKER"
  echo 'export TERM=${TERM:-xterm-256color}'
  echo 'export LANG=${LANG:-C.utf8}'
  echo 'export LC_ALL=${LC_ALL:-C.utf8}'
  echo 'if [ "${COLUMNS:-0}" -lt 1 ] || [ "${LINES:-0}" -lt 1 ]; then'
  echo '  COLUMNS=120'
  echo '  LINES=30'
  echo '  stty cols 120 rows 30 2>/dev/null || true'
  echo 'fi'
  echo 'export COLUMNS LINES'
  echo ''
  cat "$ZRC"
} > "$TMP"
cp "$TMP" "$ZRC"
rm -f "$TMP"

# zsh-autosuggestions leaves ghost text over forwarded SSH; disable it only.
sed -i 's|^if \[ -f /usr/share/zsh-autosuggestions|if false \&\& [ -f /usr/share/zsh-autosuggestions|' "$ZRC"

echo ZSH_SSH_FIXED
wc -l "$ZRC"
grep -n 'NH-SSH-FIX\|zsh-autosuggestions' "$ZRC"
