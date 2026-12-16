# Nginx virtual host defined type
define profile::webserver::vhost (
  Integer              $port,
  String               $server_name,
  Stdlib::Absolutepath $docroot,
  String               $web_user = 'www-data',
) {
  $conf_dir = $facts['os']['family'] ? {
    'Debian' => '/etc/nginx/sites-available',
    default  => '/etc/nginx/conf.d',
  }

  file { $docroot:
    ensure => directory,
    owner  => $web_user,
    group  => $web_user,
    mode   => '0755',
  }

  file { "${docroot}/index.html":
    ensure  => file,
    owner   => $web_user,
    group   => $web_user,
    mode    => '0644',
    content => "ok - ${title} on ${facts['networking']['hostname']}\n",
    require => File[$docroot],
  }

  file { "${conf_dir}/${title}.conf":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('profile/vhost.conf.epp', {
      'port'        => $port,
      'server_name' => $server_name,
      'docroot'     => $docroot,
    }),
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  if $facts['os']['family'] == 'Debian' {
    file { "/etc/nginx/sites-enabled/${title}.conf":
      ensure  => link,
      target  => "${conf_dir}/${title}.conf",
      require => File["${conf_dir}/${title}.conf"],
      notify  => Service['nginx'],
    }
  }
}
