#!/bin/bash
# Install or uninstall input-autoinhibit. Run as root: sudo ./install.sh [--uninstall]
set -euo pipefail
cd "$(dirname "$0")"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo $0 $*" >&2
  exit 1
fi

if [[ ${1:-} == --uninstall ]]; then
  systemctl disable input-autoinhibit.service 2>/dev/null || true
  rm -f /etc/udev/rules.d/90-input-autoinhibit.rules \
        /etc/systemd/system/input-autoinhibit.service \
        /usr/local/bin/input-autoinhibit
  systemctl daemon-reload
  udevadm control --reload
  # Re-enable anything that is still inhibited.
  for f in /sys/class/input/input*/inhibited; do echo 0 >"$f" 2>/dev/null || true; done
  echo "Uninstalled; all input devices re-enabled."
  exit 0
fi

install -m755 input-autoinhibit /usr/local/bin/input-autoinhibit
install -m644 input-autoinhibit.service /etc/systemd/system/input-autoinhibit.service
install -m644 90-input-autoinhibit.rules /etc/udev/rules.d/90-input-autoinhibit.rules
systemctl daemon-reload
udevadm control --reload
systemctl enable --now input-autoinhibit.service
echo "Installed. Log: journalctl -u input-autoinhibit"
