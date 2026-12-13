# Authentik VM — SSO for internal apps (auth.shomuz.com)
resource "proxmox_virtual_environment_vm" "auth" {
  provider  = proxmox.pved
  name      = "auth"
  node_name = "pved0"
  vm_id     = 117
  tags      = ["tofu", "auth", "srv"]

  on_boot = true # start automatically when pved0 boots
  started = true

  clone {
    vm_id = local.template_id # debian13-cloudinit (defined in vm.tf)
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 4096
  }

  # same settings as the template's scsi0; grows 3G -> 30G
  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 30
    discard      = "on"
    iothread     = true
    ssd          = true
  }

  # template is on vmbr1/VLAN 25 (DMZ) -> override to vmbr0/VLAN 20 (SRV), like the ops VM
  network_device {
    bridge   = "vmbr0"
    vlan_id  = 20
    firewall = true
  }

  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "192.168.20.117/24"
        gateway = "192.168.20.1"
      }
    }

    dns {
      servers = ["192.168.20.1"]
      domain  = "srv.shomuz.com"
    }

    user_account {
      username = "iuma"
      keys     = [trimspace(file("~/.ssh/id_ed25519.pub"))]
    }
  }
}

output "auth_vm" {
  value = {
    vmid = proxmox_virtual_environment_vm.auth.vm_id
    ips  = proxmox_virtual_environment_vm.auth.ipv4_addresses
  }
}
