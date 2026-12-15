# homelab

Infrastructure as code for my two-site homelab: Proxmox VMs provisioned with **OpenTofu**, configured with **Ansible**, services running as **Docker Compose** stacks, secrets encrypted in git with **SOPS + age**.

I build and run this in my spare time to learn Linux, infrastructure, networking and automation hands-on.

## Architecture

```mermaid
flowchart LR
  subgraph HOME["Homelab"]
    direction TB
    INET1((Internet)) --- RB1["MikroTik RB5009<br/>router"]
    RB1 ===|10G fiber| SW1["Brocade ICX 7150-24<br/>core switch"]
    SW1 --- PVE0["pved0 · Proxmox<br/>Lenovo M920q<br/>192.168.20.115"]
    SW1 --- NAS["Nasty · Unraid NAS<br/>NFS · SMB · S3<br/>192.168.20.100<br/>18 TB"]
  end
  subgraph REMOTE["Remote site"]
    direction TB
    INET2((Internet)) --- RB2["MikroTik RB5009<br/>router"]
    RB2 --- SW2["Brocade ICX 6450-48P<br/>PoE switch"]
    SW2 --- PVE2["pved · Proxmox<br/>Lenovo M920q"]
    SW2 --- FRG["Frigate host<br/>Lenovo M920t"]
    SW2 -.- CAM(["IP cameras ×6"])
  end
  RB1 <-.->|IPsec IKEv2 site-to-site| RB2
```
