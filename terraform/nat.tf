resource "azurerm_public_ip" "nat" {
  name                = "pip-lab02-nat-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = local.tags
}

resource "azurerm_nat_gateway" "management" {
  name                = "nat-lab02-management-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  sku_name                = "Standard"
  idle_timeout_in_minutes = 4

  tags = local.tags
}

resource "azurerm_nat_gateway_public_ip_association" "management" {
  nat_gateway_id       = azurerm_nat_gateway.management.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

resource "azurerm_subnet_nat_gateway_association" "management" {
  subnet_id      = azurerm_subnet.management.id
  nat_gateway_id = azurerm_nat_gateway.management.id

  depends_on = [
    azurerm_nat_gateway_public_ip_association.management
  ]
}