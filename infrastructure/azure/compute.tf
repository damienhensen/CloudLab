locals {
  nodes = {
    control = {
      private_ip = "10.10.1.4"
    }

    worker = {
      private_ip = "10.10.1.5"
    }
  }
}

resource "azurerm_public_ip" "nodes" {
  for_each = local.nodes

  name                = "pip-cloudlab-${each.key}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_network_interface" "nodes" {
  for_each = local.nodes

  name                = "nic-cloudlab-${each.key}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.aks.id
    private_ip_address_allocation = "Static"
    private_ip_address            = each.value.private_ip
    public_ip_address_id          = azurerm_public_ip.nodes[each.key].id
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_linux_virtual_machine" "nodes" {
  for_each = local.nodes

  name                = "vm-cloudlab-${each.key}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  size           = var.vm_size
  admin_username = var.admin_username

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.nodes[each.key].id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = azurerm_resource_group.main.tags

  depends_on = [
    azurerm_subnet_network_security_group_association.kubernetes
  ]
}