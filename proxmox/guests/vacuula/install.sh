#!/usr/bin/env bash
#
# Puts Vacuula on the container that `module "vacuula"` in ../../containers.tf
# creates. Tofu never reaches inside a guest, so this is the step that does,
# run by hand from the laptop:
#
#   ./install.sh <guest address>
#
# It installs Podman, copies vacuula.container into place, pulls the image the
# unit names, restarts the service, and waits for the server's API to answer
# on port 8050. Run it again after changing the unit (an image bump, say);
# every step is safe to repeat.
#
# The data directory, /var/lib/vacuula, is created empty on the first run and
# left alone after that. An empty one is a valid first start.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <guest address>" >&2
  exit 64
fi

guest="root@$1"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
unit="$here/vacuula.container"
image="$(sed -n 's/^Image=//p' "$unit")"

ssh "$guest" 'DEBIAN_FRONTEND=noninteractive apt-get update -qq &&
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq podman curl &&
  install -d -m 0755 /etc/containers/systemd /var/lib/vacuula'

scp -q "$unit" "$guest:/etc/containers/systemd/vacuula.container"

# $image is expanded here on purpose; the rest runs in the guest.
# shellcheck disable=SC2087
ssh "$guest" bash -s <<EOF
set -euo pipefail
podman pull -q "$image"
systemctl daemon-reload
systemctl restart vacuula.service
systemctl --no-pager --lines=0 status vacuula.service
curl -fsS --retry 30 --retry-delay 2 --retry-connrefused \
  http://localhost:8050/api/server
echo
EOF
