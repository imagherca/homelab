data "proxmox_virtual_environment_nodes" "pved" {
  provider = proxmox.pved
}

data "proxmox_virtual_environment_vms" "pved_templates" {
  provider  = proxmox.pved
  node_name = "pved0"
  filter {
    name   = "template"
    values = [true]
  }
}

output "node_names" {
  value = {
    pved = data.proxmox_virtual_environment_nodes.pved.names
  }
}

output "pved_templates" {
  value = { for vm in data.proxmox_virtual_environment_vms.pved_templates.vms : vm.name => vm.vm_id }
}
