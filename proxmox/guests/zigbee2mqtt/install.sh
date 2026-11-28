#!/usr/bin/env bash
#
# Puts zigbee2mqtt on the container that `module "zigbee2mqtt"` in
# ../../containers.tf creates. Tofu never reaches inside a guest, so this is
# the step that does, run by hand from the laptop:
#
#   ./install.sh <guest address>
#
# It installs Podman, copies zigbee2mqtt.container into place, pulls the image
# the unit names, and restarts the service. Run it again after changing the
# unit (an image bump, say); every step is safe to repeat.
#
# The data directory, /var/lib/zigbee2mqtt, is not managed here: it comes from
# a Proxmox backup or a copy of the previous install. Until it holds a
# configuration.yaml the unit refuses to start, and this script says so
# instead of starting it.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <guest address>" >&2
  exit 64
fi

guest="root@$1"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
unit="$here/zigbee2mqtt.container"
image="$(sed -n 's/^Image=//p' "$unit")"

ssh "$guest" 'DEBIAN_FRONTEND=noninteractive apt-get update -qq &&
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq podman &&
  install -d -m 0755 /etc/containers/systemd /var/lib/zigbee2mqtt'

scp -q "$unit" "$guest:/etc/containers/systemd/zigbee2mqtt.container"

# $image is expanded here on purpose; the rest runs in the guest.
# shellcheck disable=SC2087
ssh "$guest" bash -s <<EOF
set -euo pipefail
podman pull -q "$image"
systemctl daemon-reload
if [[ -f /var/lib/zigbee2mqtt/configuration.yaml ]]; then
  systemctl restart zigbee2mqtt.service
  systemctl --no-pager --lines=0 status zigbee2mqtt.service
else
  echo "No /var/lib/zigbee2mqtt/configuration.yaml yet: installed, not started."
fi
EOF
