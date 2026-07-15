resource "oci_kms_vault" "main" {
  compartment_id = var.compartment_id
  display_name   = var.vault_name
  vault_type     = "DEFAULT"
}

resource "oci_kms_key" "app_key" {
  compartment_id      = var.compartment_id
  display_name        = "${var.project_name}-app-key"
  management_endpoint = oci_kms_vault.main.management_endpoint

  key_shape {
    algorithm = "AES"
    length    = 32
  }
}

# Store example secrets in OCI Vault
resource "oci_vault_secret" "db_password" {
  compartment_id = var.compartment_id
  vault_id       = oci_kms_vault.main.id
  key_id         = oci_kms_key.app_key.id
  secret_name    = "${var.project_name}-db-password"
  description    = "Application database password"

  secret_content {
    content_type = "BASE64"
    content      = base64encode("REPLACE_WITH_REAL_SECRET")
    name         = "db-password-v1"
    stage        = "CURRENT"
  }
}

output "vault_id"             { value = oci_kms_vault.main.id }
output "vault_endpoint"       { value = oci_kms_vault.main.management_endpoint }
output "app_key_id"           { value = oci_kms_key.app_key.id }

variable "compartment_id" {}
variable "vault_name"     {}
variable "project_name"   {}
