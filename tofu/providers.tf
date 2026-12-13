variable "pve_token_pved" {
  type      = string
  sensitive = true
}

variable "pve_token_cluster" {
  type      = string
  sensitive = true
}

locals {
  ssh_key = file("~/.ssh/pve_tofu")
}

provider "proxmox" {
  alias     = "pved"
  endpoint  = "https://192.168.20.115:8006/"
  api_token = var.pve_token_pved
  insecure  = true
  ssh {
    username    = "root"
    private_key = local.ssh_key
  }
}

provider "proxmox" {
  alias     = "cluster"
  endpoint  = "https://192.168.20.21:8006/" # any cluster member works
  api_token = var.pve_token_cluster
  insecure  = true
  ssh {
    username    = "root"
    private_key = local.ssh_key
    node {
      name    = "rohan"
      address = "192.168.20.21"
    }
    node {
      name    = "hobbiton"
      address = "192.168.20.22"
    }
  }
}
