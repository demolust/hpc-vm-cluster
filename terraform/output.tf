data "libvirt_domain_interface_addresses" "cluster_node" {
  for_each = libvirt_domain.cluster_node

  # `id` is libvirt's temporary numeric runtime ID. The data source needs the
  # persistent domain name so it can still find the VM after a restart.
  domain = each.value.name
  source = "agent"
}

locals {
  node_ipv4_addresses = {
    for key, result in data.libvirt_domain_interface_addresses.cluster_node : key => flatten([
      for interface in result.interfaces : [
        for address in interface.addrs : address.addr
        if address.type == "ipv4" && address.addr != "127.0.0.1"
      ]
    ])
  }

  node_lan_addresses = {
    for key, addresses in local.node_ipv4_addresses : key => [
      for address in addresses : address
      if !cidrcontains(local.cluster_network_cidr, address)
    ]
  }
}

output "cluster_nodes_summary" {
  description = "Connection details and IP addresses for all cluster nodes"
  value = {
    for key, _ in libvirt_domain.cluster_node : key => {
      lan_ip_dhcp       = try(local.node_lan_addresses[key][0], "awaiting-address")
      cluster_ip_static = var.cluster_nodes[key].cluster_ip
      ssh_command       = "ssh ${var.os_default_user}@${try(local.node_lan_addresses[key][0], "IP_ADDRESS_PENDING")}"
    }
  }
}
