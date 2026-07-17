locals {
  server = {
    addresses = "10.27.3.1/24"
    endpoint = "vpn.my.com"
    listen_port = 50002
  }

  peers = {
    "002-my-router-home" = {
      addresses = "10.27.3.2/32"
      allowed_ips = "10.27.3.0/24"
      routing_ips = ""
    },
    "003-my-macbook" = {
      addresses = "10.27.3.3/32"
      allowed_ips = "10.27.3.0/24"
      routing_ips = ""
    }
  }
}

resource "wireguard_asymmetric_key" "peers" {
  for_each = local.peers
}

resource "wireguard_asymmetric_key" "server" {
}

data "wireguard_config_document" "peers" {
  for_each = local.peers
  private_key = wireguard_asymmetric_key.peers[each.key].private_key
  addresses = split(", ", each.value.addresses)
  
  peer {
    public_key = wireguard_asymmetric_key.server.public_key
    allowed_ips = split(", ", each.value.allowed_ips)
    persistent_keepalive = 25
    endpoint = "${local.server.endpoint}:${local.server.listen_port}"
  }
}

data "wireguard_config_document" "server" {
  private_key = wireguard_asymmetric_key.server.private_key
  addresses = split(", ", local.server.addresses)
  listen_port = local.server.listen_port
  
  dynamic "peer" {
    for_each = local.peers
    content{
      description = peer.key
      public_key = wireguard_asymmetric_key.peers[peer.key].public_key
      allowed_ips = split(",", trimsuffix(replace(format("%s,%s", peer.value.addresses, peer.value.routing_ips),"/\\s+/", ""),","))
    }
  }
}

resource "local_file" "peers" {
  for_each = local.peers
  content  = data.wireguard_config_document.peers[each.key].conf
  filename = "${path.module}/output/${each.key}.conf"
}

resource "local_file" "server" {
  content  = data.wireguard_config_document.server.conf
  filename = "${path.module}/output/server.conf"
}
