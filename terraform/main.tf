terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  tenant_id = "cc28633f-12b8-46cb-bc15-951dae239b4d"
}

# 1. Grupo de Recursos
resource "azurerm_resource_group" "rg" {
  name     = "rg-f1-valentinavasquez"
  location = "Brazil South"
}

# 2. Storage Account (Capa RAW)
resource "azurerm_storage_account" "storage" {
  name                     = "valentina9473719"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "raw" {
  name                  = "raw"
  storage_account_name  = azurerm_storage_account.storage.name
  container_access_type = "private"
}

# 3. Servidor SQL y Base de Datos dw_formula_1
resource "azurerm_mssql_server" "sqlserver" {
  name                         = "sql-f1-valentina9473719"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "adminf1"
  administrator_login_password = "Ucb.9473719!"
}

# Regla de firewall para permitir servicios de Azure (Data Factory)
resource "azurerm_mssql_firewall_rule" "allow_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sqlserver.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_mssql_database" "db" {
  name      = "dw_formula_1"
  server_id = azurerm_mssql_server.sqlserver.id
  sku_name  = "Basic"
}

# 4. Azure Data Factory
resource "azurerm_data_factory" "adf" {
  name                = "adf-f1-valentina9473719"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}