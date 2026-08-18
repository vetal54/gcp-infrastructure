# GCP Infrastructure

Terraform infrastructure-as-code for provisioning a GKE-based platform on Google
Cloud, split into two layers: base **infra** (network + cluster) and **apps**
(Kubernetes add-ons deployed on top of that cluster).

## What it does

This repo provisions a private GKE cluster on GCP together with the platform
services typically needed around it: ingress, TLS certificates, GitOps delivery,
observability, and a managed Redis cache. It's organized as reusable Terraform
modules, instantiated per environment (currently `stage`).

## Repository structure

```
modules/
  network/       VPC, subnets, Cloud NAT, firewall rules, private service access
  gke/            GKE cluster (private, Workload Identity) + autoscaling node pool
  k8s-addons/     Helm/Kubernetes add-ons deployed onto the cluster
environments/
  stage/
    infra/        Instantiates network + gke modules, holds remote state
    apps/         Instantiates k8s-addons module, reads infra's remote state
```

The `infra` and `apps` layers are separate Terraform states (GCS backend), so the
cluster can be managed independently from what's deployed on it.

## Resources overview

**`network` module**
- VPC with public and private subnets (private subnet has secondary ranges for
  GKE pods/services)
- Cloud Router + Cloud NAT for outbound internet access from private nodes
- Firewall rule allowing SSH via Identity-Aware Proxy (IAP)
- Private Service Access peering, required for Memorystore/Cloud SQL

**`gke` module**
- Private GKE cluster (VPC-native, Workload Identity enabled)
- Dedicated node-pool service account with logging/monitoring/artifact-registry
  roles
- Autoscaling node pool (1–3 nodes), Spot instances supported for cost savings

**`k8s-addons` module** (each toggleable via `enable_*` variables)
- **ingress-nginx** — cluster ingress controller
- **cert-manager** — TLS certificate automation (Let's Encrypt staging issuer)
- **ArgoCD** — GitOps continuous delivery
- **Argo Rollouts** — blue-green/canary deployment controller
- **kube-prometheus-stack** — Prometheus + Grafana monitoring
- **OpenTelemetry Collector** — metrics pipeline (OTLP → Prometheus)
- **Memorystore for Redis** — managed Redis instance, privately attached to the
  VPC

## How it's deployed

1. `infra` is applied first — it creates the VPC and GKE cluster and publishes
   their identifiers as outputs.
2. `apps` reads those outputs via `terraform_remote_state` and deploys the
   Kubernetes add-ons and Redis onto that cluster.

Each environment (e.g. `stage`) has its own `infra` and `apps` state, isolated in
a GCS backend, so environments don't share or interfere with each other's state.