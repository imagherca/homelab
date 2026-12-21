resource "proxmox_virtual_environment_vm" "vault" {
  provider  = proxmox.pved
  name      = "vault"
  node_name = "pved0"
  vm_id     = 120
  tags      = ["tofu", "vault", "srv"]
  on_boot   = true
  started   = true

  clone {
    vm_id = local.template_id
    full  = true
  }

  agent { enabled = true }

  cpu {
    cores = 1
    type  = "host"
  }

  memory {
    dedicated = 1024
    floating  = 1024
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 10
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
        address = "192.168.20.120/24"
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
