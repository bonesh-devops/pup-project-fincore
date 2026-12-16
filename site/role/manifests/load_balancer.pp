# Load balancer role
class role::load_balancer {
  include profile::base
  include profile::loadbalancer
}
