# Every LXC container on the host is one `module "<name>"` block here; see
# README.md "Adding a container".

# zigbee2mqtt in Podman. Tofu builds the empty container; what runs inside it
# comes from guests/zigbee2mqtt/ (README.md "zigbee2mqtt").
module "zigbee2mqtt" {
  source = "./modules/lxc"

  hostname = "zigbee2mqtt"
  vm_id    = 162

  node_name        = var.node_name
  datastore_id     = var.guest_datastore
  bridge           = var.bridge
  template_file_id = proxmox_download_file.debian_lxc.id
  ssh_public_keys  = [trimspace(var.ssh_public_key)]

  # Static, so the frontend (port 8080) keeps one address.
  ipv4_address = "172.16.16.39/24"
  ipv4_gateway = "172.16.16.1"

  memory    = 1024
  disk_size = 8
  tags      = ["zigbee2mqtt"]
}

# Vacuula, the local server Neato robot vacuums connect to, in Podman. Tofu
# builds the empty container; what runs inside it comes from guests/vacuula/
# (README.md "vacuula").
module "vacuula" {
  source = "./modules/lxc"

  hostname = "vacuula"
  vm_id    = 163

  node_name        = var.node_name
  datastore_id     = var.guest_datastore
  bridge           = var.bridge
  template_file_id = proxmox_download_file.debian_lxc.id
  ssh_public_keys  = [trimspace(var.ssh_public_key)]

  # The robots' own VLAN, so they reach the server and its mDNS announcements
  # directly. README.md "vacuula" lists what the tag needs of the node.
  vlan_id = 40

  # Static: the robots are flashed with this server's address, so it must
  # never change.
  ipv4_address = "10.10.40.23/24"
  ipv4_gateway = "10.10.40.1"
  # The node's own resolver is on another network and unreachable from here.
  dns_servers = ["10.10.40.1"]

  memory    = 512
  disk_size = 4
  tags      = ["vacuula"]
}
