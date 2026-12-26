#!/usr/bin/env bash
set -euo pipefail

sudo_profile=/etc/pam.d/sudo
sudo_local=/etc/pam.d/sudo_local
template=/etc/pam.d/sudo_local.template
touch_id_rule='^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_tid[.]so([[:space:]]|$)'
include_rule='^[[:space:]]*auth[[:space:]]+include[[:space:]]+sudo_local([[:space:]]|$)'

if [[ $(uname -s) != Darwin ]]; then
  echo "This setup is for macOS." >&2
  exit 1
fi

if grep -Eq "$touch_id_rule" "$sudo_profile"; then
  echo "Touch ID is already configured for sudo."
  exit 0
fi

if [[ ! -r "$template" ]] || ! grep -Eq "$include_rule" "$sudo_profile"; then
  echo "This macOS sudo configuration does not provide the sudo_local template and include." >&2
  exit 1
fi

if [[ -e "$sudo_local" || -L "$sudo_local" ]]; then
  if grep -Eq "$touch_id_rule" "$sudo_local"; then
    echo "Touch ID is already configured for sudo."
    exit 0
  fi

  echo "Review the existing $sudo_local with sudoedit and compare it with $template." >&2
  exit 1
fi

sudo /bin/sh -eu -s -- "$template" "$sudo_local" "$touch_id_rule" <<'PAM_SETUP'
temp_file=$(/usr/bin/mktemp "$2.XXXXXXXX")
trap '/bin/rm -f -- "$temp_file"' EXIT
/usr/bin/sed -E "s/^#[[:space:]]*(auth[[:space:]]+sufficient[[:space:]]+pam_tid[.]so([[:space:]].*)?)$/\1/" "$1" > "$temp_file"
/usr/bin/grep -Eq "$3" "$temp_file"
/bin/chmod 0444 "$temp_file"
/bin/ln -h "$temp_file" "$2"
PAM_SETUP

echo "Touch ID is configured for sudo. Test from Terminal with sudo -k, then sudo -v."
