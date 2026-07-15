terraform {
  required_version = ">= 1.5.0"
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    # OCI Object Storage backend (S3-compatible)
    # Configure via: terraform init -backend-config=backend.conf
    bucket                      = "terraform-state"
    key                         = "oci-devops-platform/terraform.tfstate"
    region                      = "us-ashburn-1"
    endpoint                    = "https://<namespace>.compat.objectstorage.us-ashburn-1.oraclecloud.com"
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    force_path_style            = true
  }
}

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

module "vcn" {
  source         = "./modules/vcn"
  compartment_id = var.compartment_id
  vcn_name       = "${var.project_name}-vcn"
  vcn_cidr       = var.vcn_cidr
  environment    = var.environment
}

module "vault" {
  source         = "./modules/vault"
  compartment_id = var.compartment_id
  vault_name     = "${var.project_name}-vault"
  project_name   = var.project_name
}

module "oke" {
  source              = "./modules/oke"
  compartment_id      = var.compartment_id
  cluster_name        = "${var.project_name}-oke"
  vcn_id              = module.vcn.vcn_id
  subnet_id           = module.vcn.private_subnet_id
  lb_subnet_id        = module.vcn.public_subnet_id
  kubernetes_version  = var.kubernetes_version
  node_shape          = var.node_shape
  node_count          = var.node_count
  environment         = var.environment
}

# OCI DevOps Project
resource "oci_devops_project" "main" {
  compartment_id = var.compartment_id
  name           = "${var.project_name}-devops"
  description    = "OCI DevOps Platform for ${var.project_name}"
  notification_config {
    topic_id = oci_ons_notification_topic.devops.id
  }
}

# OCI Notification Topic for DevOps events
resource "oci_ons_notification_topic" "devops" {
  compartment_id = var.compartment_id
  name           = "${var.project_name}-devops-notifications"
}

# OCIR (Oracle Container Registry) — image repo
resource "oci_artifacts_container_repository" "app" {
  compartment_id = var.compartment_id
  display_name   = "${var.project_name}/app"
  is_public      = false
}
