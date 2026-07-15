output "vcn_id" {
  value = module.vcn.vcn_id
}

output "oke_cluster_id" {
  value = module.oke.cluster_id
}

output "oke_kubeconfig_command" {
  value = "oci ce cluster create-kubeconfig --cluster-id ${module.oke.cluster_id} --region ${var.region} --token-version 2.0.0"
}

output "ocir_repo" {
  value = oci_artifacts_container_repository.app.display_name
}

output "devops_project_id" {
  value = oci_devops_project.main.id
}
