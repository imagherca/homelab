locals {
  template_id = one([
    for vm in data.proxmox_virtual_environment_vms.pved_templates.vms :
    vm.vm_id if vm.name == "debian13-cloudinit"
  ])
}
