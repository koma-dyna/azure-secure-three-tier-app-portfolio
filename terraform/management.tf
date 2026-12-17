resource "azurerm_network_interface" "management" {
  name                = "nic-lab02-management-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.management.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.tags
}

resource "azurerm_linux_virtual_machine" "management" {
  name                = "vm-lab02-management-01"
  resource_group_name = azurerm_resource_group.application.name
  location            = local.location
  size                = "Standard_DS1_v2"

  admin_username                  = "azureadmin"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.management.id
  ]

  admin_ssh_key {
    username   = "azureadmin"
    public_key = var.management_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = local.tags

  identity {
    type = "SystemAssigned"
  }
}


resource "azurerm_network_security_group" "management" {
  name                = "nsg-lab02-management-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  security_rule {
    name                       = "Allow-SSH-From-Bastion"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.83.4.0/26"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-Other-Inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.tags
}

resource "azurerm_subnet_network_security_group_association" "management" {
  subnet_id                 = azurerm_subnet.management.id
  network_security_group_id = azurerm_network_security_group.management.id
}

resource "azurerm_role_assignment" "management_deployment" {
  scope                = azurerm_linux_web_app.application["backend"].id
  role_definition_name = "Website Contributor"
  principal_id         = azurerm_linux_virtual_machine.management.identity[0].principal_id
}