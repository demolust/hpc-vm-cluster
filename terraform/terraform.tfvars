
os_image_url    = "https://repo.almalinux.org/almalinux/9/cloud/x86_64/images/AlmaLinux-9-GenericCloud-latest.x86_64.qcow2"
os_default_user = "almalinux"

cluster_network_baseip = "10.99.0.0"
cluster_network_pref   = 24
root_disk_size_bytes   = 21474836480 # 20 GB
vm_cpu_mode            = "host-passthrough"
lan_mac_base           = "02:54:00:00:00"
cluster_mac_base       = "02:54:00:00:01"

cluster_nodes = {
  control-01 = {
    vcpu       = 2
    memory     = 2048
    cluster_ip = "10.99.0.10"
  }
  prod-01 = {
    vcpu       = 4
    memory     = 4096
    cluster_ip = "10.99.0.11"
  }
  prod-02 = {
    vcpu       = 4
    memory     = 4096
    cluster_ip = "10.99.0.12"
  }
}
