# Forgejo VM - git.shomuz.com
resource "proxmox_virtual_environment_vm" "forgejo" {
  provider  = proxmox.pved
  name      = "forgejo"
  node_name = "pved0"
  vm_id     = 118
  tags      = ["tofu", "forgejo", "srv"]

  on_boot = true
  started = true

  clone {
    vm_id = local.template_id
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
    floating  = 4096
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 40
    discard      = "on"
    iothread     = true
    ssd          = true
  }

  network_device {
    bridge   = "vmbr0"
    vlan_id  = 20
    firewall = true
  }

  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "192.168.20.118/24"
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

output "forgejo_vm" {
  value = {
    vmid = proxmox_virtual_environment_vm.forgejo.vm_id
    ips  = proxmox_virtual_environment_vm.forgejo.ipv4_addresses
  }
}
