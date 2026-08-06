#cloud-config
hostname: ${hostname}
manage_etc_hosts: true

users:
  - name: ${os_default_user}
    sudo: ALL=(ALL) NOPASSWD:ALL
    groups: wheel
    shell: /bin/bash
    ssh_authorized_keys:
      - ${ssh_key}

bootcmd:
  - systemctl enable serial-getty@ttyS0.service

package_update: true
packages:
  - htop
  - curl
  - openssh-server
  - qemu-guest-agent

runcmd:
  - systemctl enable --now sshd
  - systemctl enable --now qemu-guest-agent
