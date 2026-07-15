# Architecture

```mermaid
flowchart TD
    Dev[Developer Push] --> GH[GitHub Actions CI]
    GH -->|build + Trivy scan| OCIR[OCIR\nOracle Container Registry]
    GH -->|trigger| ODP[OCI DevOps\nDeploy Pipeline]
    ODP -->|pull secrets| Vault[OCI Vault\nKMS + Secrets]
    ODP -->|helm deploy| OKE[OKE Cluster\nOracle Kubernetes Engine]
    OKE --> Pods[App Pods]
    Pods --> OCI_LB[OCI Load Balancer\nFlexible Shape]
    Pods --> Prom[Prometheus]
    Prom --> Grafana[Grafana Dashboards]
    Prom --> OCI_Mon[OCI Monitoring Service]
    TF[Terraform] -->|provision| VCN[OCI VCN\nPublic + Private Subnets]
    TF -->|provision| OKE
    TF -->|provision| Vault
    TF -->|provision| OCIR
    Ansible[Ansible] -->|configure| Instances[OCI Compute Instances\nBastion + Workers]
```

## OCI Services Used

| Service | Purpose |
|---------|---------|
| OKE (Oracle Kubernetes Engine) | Managed Kubernetes cluster |
| OCIR (Oracle Container Registry) | Private Docker image registry |
| OCI DevOps | CI/CD build + deploy pipelines |
| OCI Vault + KMS | Secret management + encryption keys |
| OCI VCN | Virtual Cloud Network (VPC equivalent) |
| OCI Load Balancer | Flexible shape LB for K8s services |
| OCI Monitoring | Native cloud metrics + alerting |
| OCI Object Storage | Terraform remote state backend |
