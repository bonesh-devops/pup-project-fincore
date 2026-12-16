node default {
  $role = $trusted['extensions']['pp_role']

  case $role {
    'web_server':    { include role::web_server }
    'db_server':     { include role::db_server }
    'load_balancer': { include role::load_balancer }
    default: {
      case $facts['networking']['hostname'] {
        /^web\d+/: { include role::web_server }
        /^db\d+/:  { include role::db_server }
        /^lb\d+/:  { include role::load_balancer }
        default:   { include profile::base }
      }
    }
  }
}
