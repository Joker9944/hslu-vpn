#!/usr/bin/env bash
set -euo pipefail

: "${HOST_UID:?}" "${HOST_GID:?}"

cleanup() {
	pkill -x pulsesecure || true
	pkill -x microsocks || true
	pkill -x dbus-daemon || true
}
trap cleanup EXIT

mkdir -p /run/dbus /var/log/pulsesecure/logging /var/lib/pulsesecure/pulse
dbus-uuidgen --ensure
dbus-daemon --system --fork

/opt/pulsesecure/bin/pulsesecure
for _ in $(seq 50); do
	grep -q 'boolean true' <<<"$(dbus-send --system --print-reply --dest=org.freedesktop.DBus / \
		org.freedesktop.DBus.NameHasOwner string:net.psecure.pulse 2>/dev/null)" && break
	sleep 0.2
done

microsocks -i 0.0.0.0 -p 1080 &

export HOME=/home/vpn XDG_RUNTIME_DIR=/tmp/runtime
install -d -m 700 "$XDG_RUNTIME_DIR"
chown "$HOST_UID:$HOST_GID" "$HOME" "$XDG_RUNTIME_DIR"
setpriv --reuid="$HOST_UID" --regid="$HOST_GID" --clear-groups \
	dbus-run-session -- /opt/pulsesecure/bin/pulseUI &

# pulseUI only minimizes on close, so stopping the container is the way out.
trap 'exit 0' INT TERM
wait $!
