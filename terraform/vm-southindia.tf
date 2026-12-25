
resource "azurerm_resource_group" "vm_southindia" {
  name     = "rg-smart-campus-vm-southindia"
  location = "South India"

  tags = {
    project     = "Smart Campus Issue Reporting"
    environment = "development"
  }
}

resource "azurerm_virtual_network" "vm_southindia" {
  name                = "vnet-smart-campus-southindia"
  address_space       = ["10.1.0.0/16"]
  location            = azurerm_resource_group.vm_southindia.location
  resource_group_name = azurerm_resource_group.vm_southindia.name
}

resource "azurerm_subnet" "vm_southindia" {
  name                 = "snet-smart-campus-southindia"
  resource_group_name  = azurerm_resource_group.vm_southindia.name
  virtual_network_name = azurerm_virtual_network.vm_southindia.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_public_ip" "vm_southindia" {
  name                = "pip-smart-campus-southindia"
  location            = azurerm_resource_group.vm_southindia.location
  resource_group_name = azurerm_resource_group.vm_southindia.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    project     = "Smart Campus Issue Reporting"
    environment = "development"
  }
}

resource "azurerm_network_interface" "vm_southindia" {
  name                = "nic-smart-campus-southindia"
  location            = azurerm_resource_group.vm_southindia.location
  resource_group_name = azurerm_resource_group.vm_southindia.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm_southindia.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_southindia.id
  }

  tags = {
    project     = "Smart Campus Issue Reporting"
    environment = "development"
  }
}

resource "azurerm_linux_virtual_machine" "campus" {
  name                = "vm-smart-campus-southindia"
  resource_group_name = azurerm_resource_group.vm_southindia.name
  location            = azurerm_resource_group.vm_southindia.location
  size                = "Standard_B2s_v2"

  admin_username                  = "azureuser"
  network_interface_ids           = [azurerm_network_interface.vm_southindia.id]
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand("~/.ssh/id_ed25519.pub"))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    project     = "Smart Campus Issue Reporting"
    environment = "development"
  }
}
