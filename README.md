# input-autoinhibit

Automatically disable your laptop's **built-in keyboard** while an external
keyboard is connected, and its **touchpad / TrackPoint** while an external mouse
is connected. Unplug the external device and the built-in one comes right back.

It works **system-wide**, at the kernel level: Wayland compositors, X11, the
login screen and the text console all stop receiving input from the built-in
device. No desktop-environment or compositor support needed.

## How it works

Linux (5.11+) exposes an `inhibited` switch for every input device at
`/sys/class/input/inputN/inhibited`. While it is `1`, the device delivers no
events to anyone.

- A **udev rule** re-runs a small systemd oneshot service whenever any input
  device is added or removed (and the service runs once at boot).
- The **script** classifies devices using udev's own properties:
  - *External*: bus `usb` or `bluetooth`.
  - *Built-in*: bus `i8042` (PS/2: laptop keyboards, TrackPoints) or `i2c`
    (most modern touchpads).
- Built-in **keyboards** are inhibited while an external keyboard exists;
  built-in **pointers** (mouse, touchpad, pointing stick) while an external
  mouse/touchpad exists.
- Gaming mice often expose an extra "keyboard" interface for their macro
  buttons. A keyboard interface on the same physical USB device as a mouse
  interface is **not** counted as an external keyboard, so plugging in just a
  mouse never kills your laptop keyboard.
- Virtual devices (uinput, remappers like keyd/kmonad) are ignored.

## Install

```bash
git clone https://github.com/zapedge/input-autoinhibit.git
cd input-autoinhibit
sudo ./install.sh
```

Uninstall (also re-enables every device):

```bash
sudo ./install.sh --uninstall
```

## Usage

Nothing to do; just plug things in. To see what it decided:

```bash
journalctl -u input-autoinhibit
```

Example:

```
external keyboard=1 mouse=1
AT Translated Set 2 keyboard: inhibited=1
TPPS/2 Elan TrackPoint: inhibited=1
ELAN06C2:00 04F3:3195 Touchpad: inhibited=1
```

Temporarily keep everything enabled:

```bash
sudo touch /etc/input-autoinhibit.disabled
sudo systemctl start input-autoinhibit
# undo: sudo rm /etc/input-autoinhibit.disabled && sudo systemctl start input-autoinhibit
```

## Safety

- A built-in device is only ever disabled while an external device of the same
  kind is present; unplugging it re-enables the built-in one within ~1 s.
- `inhibited` is not persistent: a reboot without external devices always
  boots with everything enabled.

## Requirements

Linux 5.11+, systemd, udev. Tested on Arch Linux (ThinkPad, Hyprland).

## License

MIT
