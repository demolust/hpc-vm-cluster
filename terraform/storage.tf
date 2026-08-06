resource "libvirt_volume" "os_base" {
  name     = "almalinux-base.qcow2"
  pool     = "default"
  capacity = var.root_disk_size_bytes

  target = {
    format = {
      type = "qcow2"
    }
  }

  create = {
    content = {
      url = var.os_image_url
    }
  }
}

resource "libvirt_volume" "vm_root_disk" {
  for_each = var.cluster_nodes

  name     = "${each.key}-root.qcow2"
  pool     = "default"
  capacity = var.root_disk_size_bytes

  target = {
    format = {
      type = "qcow2"
    }
  }

  backing_store = {
    path = libvirt_volume.os_base.path
    format = {
      type = "qcow2"
    }
  }
}

# libvirt_cloudinit_disk creates the ISO locally, so it must be uploaded
# as a volume before a domain can attach it.
resource "libvirt_volume" "node_init" {
  for_each = var.cluster_nodes

  name = "${each.key}-init.iso"
  pool = "default"

  create = {
    content = {
      url = libvirt_cloudinit_disk.node_init[each.key].path
    }
  }

  lifecycle {
    replace_triggered_by = [libvirt_cloudinit_disk.node_init[each.key]]
  }
}
