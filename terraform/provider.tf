provider "libvirt" {
  # qemu+sshcmd uses the native SSH client and respects ~/.ssh/config.
  uri = "qemu+sshcmd://${var.QEMU_USER}@${var.QEMU_HOST}/system"
}
