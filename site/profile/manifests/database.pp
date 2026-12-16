# PostgreSQL database profile
class profile::database (
  String  $db_name,
  String  $db_user,
  String  $db_password,
  String  $api_key,
  Integer $backup_hour = 2,
) {
  class { 'postgresql::server':
    listen_addresses  => '*',
    postgres_password => $db_password,
  }

  postgresql::server::db { $db_name:
    user     => $db_user,
    password => postgresql::postgresql_password($db_user, $db_password),
    require  => Class['postgresql::server'],
  }

  file { ['/var/backups', '/var/backups/pg']:
    ensure => directory,
    owner  => 'postgres',
    group  => 'postgres',
    mode   => '0750',
  }

  exec { 'seed_pg_backup_dir':
    command => "/bin/touch /var/backups/pg/.ready_${db_name}",
    creates => "/var/backups/pg/.ready_${db_name}",
    require => File['/var/backups/pg'],
  }

  cron { 'pg_nightly_dump':
    command => "/usr/bin/pg_dump ${db_name} > /var/backups/pg/${db_name}_\$(date +\\%F).sql",
    user    => 'postgres',
    hour    => $backup_hour,
    minute  => 0,
    require => File['/var/backups/pg'],
  }
}
