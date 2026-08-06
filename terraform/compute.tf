resource "libvirt_cloudinit_disk" "node_init" {
  for_each = var.cluster_nodes

  name = "${each.key}-init"

  user_data = templatefile("${path.module}/templates/cloud_init.yml.tpl", {
    hostname        = each.key
    os_default_user = var.os_default_user
    ssh_key         = var.SSH_PUBKEY
  })

  meta_data = <<-YAML
    instance-id: ${each.key}
    local-hostname: ${each.key}
  YAML

  network_config = templatefile("${path.module}/templates/network_config.yml.tpl", {
    lan_mac              = local.node_macs[each.key].lan
    cluster_mac          = local.node_macs[each.key].cluster
    cluster_ip           = each.value.cluster_ip
    cluster_network_pref = var.cluster_network_pref
  })
}

resource "libvirt_domain" "cluster_node" {
  for_each = var.cluster_nodes

  name        = each.key
  vcpu        = each.value.vcpu
  memory      = each.value.memory
  memory_unit = "MiB"
  type        = "kvm"
  autostart   = true

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
    bios = {
      use_serial = "yes"
    }
  }

  cpu = {
    mode = var.vm_cpu_mode
  }

  features = {
    acpi = true
  }

  devices = {
    disks = [
      {
        source = {
          volume = {
            pool   = libvirt_volume.vm_root_disk[each.key].pool
            volume = libvirt_volume.vm_root_disk[each.key].name
          }
        }
        target = {
          dev = "sda"
          bus = "sata"
        }
        driver = {
          type = "qcow2"
        }
      },
      {
        device = "cdrom"
        source = {
          volume = {
            pool   = libvirt_volume.node_init[each.key].pool
            volume = libvirt_volume.node_init[each.key].name
          }
        }
        target = {
          dev = "sdb"
          bus = "sata"
        }
      },
    ]

    interfaces = [
      {
        type = "bridge"
        mac = {
          address = local.node_macs[each.key].lan
        }
        model = {
          type = "virtio"
        }
        source = {
          bridge = {
            bridge = "br0"
          }
        }
        wait_for_ip = {
          source  = "agent"
          timeout = 600
        }
      },
      {
        type = "network"
        mac = {
          address = local.node_macs[each.key].cluster
        }
        model = {
          type = "virtio"
        }
        source = {
          network = {
            network = libvirt_network.cluster_net.name
          }
        }
      },
    ]

    channels = [{
      source = {
        unix = {
          mode = "bind"
        }
      }
      target = {
        virt_io = {
          name = "org.qemu.guest_agent.0"
        }
      }
    }]

    # A serial console lets `virsh console <name>` show boot and login output.
    consoles = [{
      target = {
        type = "serial"
      }
    }]
  }

  running = true
}
