locals {
  cluster_network_cidr = "${var.cluster_network_baseip}/${var.cluster_network_pref}"
  node_macs = {
    for name, suffix in random_id.node_mac_suffix : name => {
      lan     = "${var.lan_mac_base}:${suffix.hex}"
      cluster = "${var.cluster_mac_base}:${suffix.hex}"
    }
  }
}

resource "random_id" "node_mac_suffix" {
  for_each    = var.cluster_nodes
  byte_length = 1
}

resource "libvirt_network" "cluster_net" {
  name      = "cluster_isolated"
  autostart = true

  domain = {
    name = "cluster.local"
  }

  ips = [{
    address = cidrhost(local.cluster_network_cidr, 1)
    prefix  = var.cluster_network_pref
  }]
}
