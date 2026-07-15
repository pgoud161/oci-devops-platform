resource "oci_containerengine_cluster" "oke" {
  compartment_id     = var.compartment_id
  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version
  vcn_id             = var.vcn_id

  endpoint_config {
    is_public_ip_enabled = false
    subnet_id            = var.subnet_id
  }

  options {
    service_lb_subnet_ids = [var.lb_subnet_id]
    add_ons {
      is_dashboard_enabled = false
      is_tiller_enabled    = false
    }
    kubernetes_network_config {
      pods_cidr     = "10.244.0.0/16"
      services_cidr = "10.96.0.0/16"
    }
  }

  cluster_pod_network_options {
    cni_type = "FLANNEL_OVERLAY"
  }
}

resource "oci_containerengine_node_pool" "workers" {
  compartment_id     = var.compartment_id
  cluster_id         = oci_containerengine_cluster.oke.id
  name               = "${var.cluster_name}-workers"
  kubernetes_version = var.kubernetes_version

  node_shape = var.node_shape
  node_shape_config {
    ocpus         = 2
    memory_in_gbs = 16
  }

  node_source_details {
    image_id    = data.oci_core_images.ol8.images[0].id
    source_type = "IMAGE"
    boot_volume_size_in_gbs = 50
  }

  node_config_details {
    size = var.node_count
    placement_configs {
      availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
      subnet_id           = var.subnet_id
    }
  }

  node_metadata = {
    user_data = base64encode(<<-EOF
      #!/bin/bash
      # Node bootstrap handled by OKE
    EOF
    )
  }
}

data "oci_core_images" "ol8" {
  compartment_id           = var.compartment_id
  operating_system         = "Oracle Linux"
  operating_system_version = "8"
  shape                    = var.node_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

output "cluster_id"       { value = oci_containerengine_cluster.oke.id }
output "node_pool_id"     { value = oci_containerengine_node_pool.workers.id }
output "kubernetes_version"{ value = oci_containerengine_cluster.oke.kubernetes_version }

variable "compartment_id"     {}
variable "cluster_name"       {}
variable "vcn_id"             {}
variable "subnet_id"          {}
variable "lb_subnet_id"       {}
variable "kubernetes_version" { default = "v1.29.1" }
variable "node_shape"         { default = "VM.Standard.E4.Flex" }
variable "node_count"         { default = 2 }
variable "environment"        { default = "dev" }
