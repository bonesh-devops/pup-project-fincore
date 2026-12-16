# Base OS config profile
class profile::base (
  String               $ntp_package,
  String               $ntp_service,
  Stdlib::Absolutepath $ntp_config,
  Array[String]        $ntp_servers,
  String               $ssh_service,
  Stdlib::Absolutepath $sftp_subsystem,
  Integer              $ssh_port,
  Boolean              $ssh_permit_root_login,
  Boolean              $ssh_password_auth,
  Array[String]        $admin_users,
  Hash                 $firewall_rules,
  Boolean              $manage_firewall = false,
) {
  package { $ntp_package:
    ensure => installed,
  }

  file { $ntp_config:
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('profile/chrony.conf.epp', {
      'servers' => $ntp_servers,
    }),
  }

  service { $ntp_service:
    ensure => running,
    enable => true,
  }

  Package[$ntp_package] -> File[$ntp_config] ~> Service[$ntp_service]

  package { 'openssh-server':
    ensure => installed,
  }

  file { '/etc/ssh/sshd_config':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0600',
    content => epp('profile/sshd_config.epp', {
      'ssh_port'          => $ssh_port,
      'permit_root_login' => $ssh_permit_root_login,
      'password_auth'     => $ssh_password_auth,
      'sftp_subsystem'    => $sftp_subsystem,
    }),
    require => Package['openssh-server'],
    notify  => Service[$ssh_service],
  }

  service { $ssh_service:
    ensure => running,
    enable => true,
  }

  file { '/etc/motd':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('profile/motd.epp', {
      'fqdn'        => $facts['networking']['fqdn'],
      'os_family'   => $facts['os']['family'],
      'ip_address'  => $facts['networking']['ip'],
      'cpu_count'   => $facts['processors']['count'],
      'environment' => $server_facts['environment'],
    }),
  }

  group { 'finops':
    ensure => present,
  }

  $normalized_users = $admin_users.map |String $u| { downcase($u) }

  $normalized_users.each |String $username| {
    user { $username:
      ensure     => present,
      gid        => 'finops',
      managehome => true,
      shell      => '/bin/bash',
      require    => Group['finops'],
    }
  }

  $tier = $trusted['extensions']['pp_role'] ? {
    'web_server'    => 'web',
    'db_server'     => 'db',
    'load_balancer' => 'lb',
    default         => 'base',
  }

  file { ['/etc/facter', '/etc/facter/facts.d']:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { '/etc/facter/facts.d/fincore.yaml':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "---\ndeployment_tier: ${tier}\nenv_name: ${server_facts['environment']}\n",
    require => File['/etc/facter/facts.d'],
  }

  if $manage_firewall {
    $firewall_rules.each |String $rule_name, Hash $rule_params| {
      firewall { $rule_name:
        * => $rule_params,
      }
    }
  }
}
