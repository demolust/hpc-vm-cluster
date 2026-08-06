variable "QEMU_USER" {
  description = "SSH user used to connect to the libvirt host"
  type        = string
}

variable "QEMU_HOST" {
  description = "Hostname or SSH config alias of the libvirt host"
  type        = string
}

variable "SSH_PUBKEY" {
  description = "SSH public key installed for the default OS user"
  type        = string
}

variable "os_image_url" {
  description = "URL for the AlmaLinux cloud image"
  type        = string
}

variable "os_default_user" {
  description = "Default OS user"
  type        = string
}

variable "cluster_network_baseip" {
  description = "Base IP block for the isolated cluster network"
  type        = string
}

variable "cluster_network_pref" {
  description = "CIDR Prefix block for the isolated cluster network"
  type        = number
}

variable "root_disk_size_bytes" {
  description = "Size of the root disk in bytes (e.g., 21474836480 for 20GB)"
  type        = number
}

variable "vm_cpu_mode" {
  description = "CPU mode exposed to each VM"
  type        = string
}

variable "lan_mac_base" {
  description = "First five octets of the LAN MAC address"
  type        = string
}

variable "cluster_mac_base" {
  description = "First five octets of the cluster MAC address"
  type        = string
}

variable "cluster_nodes" {
  description = "Map of cluster nodes and their configurations"
  type = map(object({
    vcpu       = number
    memory     = number
    cluster_ip = string
  }))
}
