version: 2
ethernets:
  lan:
    match:
      macaddress: ${lan_mac}
    dhcp4: true

  cluster:
    match:
      macaddress: ${cluster_mac}
    dhcp4: false
    addresses:
      - ${cluster_ip}/${cluster_network_pref}
