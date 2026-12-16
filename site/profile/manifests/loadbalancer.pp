# HAProxy load balancer profile
class profile::loadbalancer {
  class { 'haproxy':
    global_options   => {
      'log'     => '/dev/log local0',
      'maxconn' => '4096',
    },
    defaults_options => {
      'mode'    => 'http',
      'timeout' => ['connect 5000ms', 'client 50000ms', 'server 50000ms'],
    },
  }

  haproxy::listen { 'fincore_http':
    ipaddress => '0.0.0.0',
    ports     => '80',
    mode      => 'http',
    options   => {
      'balance' => 'roundrobin',
    },
  }

  Haproxy::Balancermember <<| tag == "pool_${server_facts['environment']}" |>>
}
