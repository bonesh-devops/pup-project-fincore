Facter.add(:compliance_status) do
  confine kernel: 'Linux'
  setcode do
    sshd = '/etc/ssh/sshd_config'
    motd = '/etc/motd'

    root_disabled = File.exist?(sshd) && File.read(sshd).match?(/^PermitRootLogin\s+no$/)
    banner_set = File.exist?(motd) && File.read(motd).include?('FinCore Systems')

    {
      'ssh_root_disabled' => root_disabled,
      'motd_configured'   => banner_set,
      'compliant'         => root_disabled && banner_set,
    }
  end
end
