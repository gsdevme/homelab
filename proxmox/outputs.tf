# Add an output per container or VM module so `tofu output` shows its VM ID
# and address, e.g.
#
#   output "example" {
#     value = { vm_id = module.example.vm_id, ipv4 = module.example.ipv4 }
#   }

output "zigbee2mqtt" {
  value = { vm_id = module.zigbee2mqtt.vm_id, ipv4 = module.zigbee2mqtt.ipv4 }
}

output "vacuula" {
  value = { vm_id = module.vacuula.vm_id, ipv4 = module.vacuula.ipv4 }
}
