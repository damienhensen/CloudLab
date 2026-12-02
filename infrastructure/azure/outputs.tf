output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "resource_group_id" {
  value = azurerm_resource_group.main.id
}

output "virtual_network_id" {
  value = azurerm_virtual_network.main.id
}

output "aks_subnet_id" {
  value = azurerm_subnet.aks.id
}

output "acr_name" {
  value = azurerm_container_registry.main.name
}

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}

output "node_public_ips" {
  value = {
    for name, ip in azurerm_public_ip.nodes :
    name => ip.ip_address
  }
}

output "node_private_ips" {
  value = {
    for name, nic in azurerm_network_interface.nodes :
    name => nic.private_ip_address
  }
}