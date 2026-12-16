# Nginx web server profile
class profile::webserver (
  String $web_user,
  Hash   $vhosts = {},
) {
  if $facts['os']['family'] == 'Debian' {
    $runtime_packages = ['php-fpm', 'python3']
  } elsif $facts['os']['family'] == 'RedHat' {
    $runtime_packages = ['php-fpm', 'python3']
  } else {
    $runtime_packages = ['python3']
  }

  package { ['nginx'] + $runtime_packages:
    ensure => installed,
  }

  service { 'nginx':
    ensure  => running,
    enable  => true,
    require => Package['nginx'],
  }

  $vhosts.each |String $name, Hash $cfg| {
    profile::webserver::vhost { $name:
      port        => $cfg['port'],
      server_name => $cfg['server_name'],
      docroot     => $cfg['docroot'],
      web_user    => $web_user,
    }
  }

  @@haproxy::balancermember { "web-${facts['networking']['fqdn']}":
    listening_service => 'fincore_http',
    server_names      => $facts['networking']['hostname'],
    ipaddresses       => $facts['networking']['ip'],
    ports             => '80',
    options           => 'check',
    tag               => "pool_${server_facts['environment']}",
  }
}
