
terraform {
  required_version = ">= 1.2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = "6ad6ee3f-8259-42ad-a5c0-f9a7fc3ef6c2"
}

resource "azurerm_resource_group" "campus" {
  name     = "rg-smart-campus-dev"
  location = "Central India"

  tags = {
    project     = "Smart Campus Issue Reporting"
    environment = "development"
  }
}

resource "azurerm_virtual_network" "campus" {
  name                = "vnet-smart-campus-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.campus.location
  resource_group_name = azurerm_resource_group.campus.name
}

resource "azurerm_subnet" "campus" {
  name                 = "snet-smart-campus-dev"
  resource_group_name  = azurerm_resource_group.campus.name
  virtual_network_name = azurerm_virtual_network.campus.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "campus" {
  name                = "pip-smart-campus-dev"
  location            = azurerm_resource_group.campus.location
  resource_group_name = azurerm_resource_group.campus.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "campus" {
  name                = "nic-smart-campus-dev"
  location            = azurerm_resource_group.campus.location
  resource_group_name = azurerm_resource_group.campus.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.campus.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.campus.id
  }
}