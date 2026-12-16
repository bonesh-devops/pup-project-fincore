# Web server role
class role::web_server {
  include profile::base
  include profile::webserver
}
