terraform {
        required_providers {
                azurerm = {
                        source = "hashicorp/azurerm"
                        version = "~> 4.0"
                }
          }
        }

provider "azurerm" {
        features {}
        resource_provider_registrations = "none"
}

variable "resource_group_name" {
        type = string
}

variable "storage_account_name" {
        type = string
}

data "azurerm_storage_account" "lab" {
        name = var.storage_account_name
        resource_group_name = var.resource_group_name
}

output "account_summary" {
        value = {
                tier = data.azurerm_storage_account.lab.account_tier
                replication = data.azurerm_storage_account.lab.account_replication_type
                min_tls = data.azurerm_storage_account.lab.min_tls_version
                blob_url = data.azurerm_storage_account.lab.primary_blob_endpoint
                }
        }

# resource "azurerm_storage_container" "data" {
#         name = "lab-data"
#         storage_account_name = data.azurerm_storage_account.lab.name
#         container_access_type = "private"
#         }

# resource "azurerm_storage_blob" "sample" {
#         name = "data/hello.txt"
#         storage_account_name   = data.azurerm_storage_account.lab.name
#         storage_container_name = azurerm_storage_container.data.name
#         type = "Block"
#         source_content = "AZ-104 lab blob"
#         }


resource "azurerm_storage_management_policy" "lifecycle" {
        storage_account_id = data.azurerm_storage_account.lab.id


        rule {
                name = "age-out-lab-data"
                enabled = true

        filters {
                prefix_match = ["lab-data/data/"]
                blob_types   = ["blockBlob"]
                }

        actions {
                base_blob {
                        tier_to_cool_after_days_since_modification_greater_than    = 30
                        tier_to_archive_after_days_since_modification_greater_than = 90
                        delete_after_days_since_modification_greater_than          = 365
                        }
                version {
                        delete_after_days_since_creation = 90
                        }
                }
        }
}