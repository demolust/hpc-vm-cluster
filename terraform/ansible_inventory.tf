# These files are managed by OpenTofu.  Re-running apply refreshes the LAN
# addresses reported by qemu-guest-agent and rewrites both inventories.
resource "local_file" "control_nodes_inventory" {
  filename = "${path.module}/../ansible/inventories/control_nodes.yml"

  content = yamlencode({
    control_nodes = {
      hosts = {
        for name, node in var.cluster_nodes : name => {
          ansible_host = try(local.node_lan_addresses[name][0], "IP_ADDRESS_PENDING")
          isolated_ip  = node.cluster_ip
        }
        if startswith(name, "control-")
      }
    }
  })
}

resource "local_file" "prod_nodes_inventory" {
  filename = "${path.module}/../ansible/inventories/prod_nodes.yml"

  content = yamlencode({
    prod_nodes = {
      hosts = {
        for name, node in var.cluster_nodes : name => {
          ansible_host = try(local.node_lan_addresses[name][0], "IP_ADDRESS_PENDING")
          isolated_ip  = node.cluster_ip
        }
        if startswith(name, "prod-")
      }
    }
  })
}
