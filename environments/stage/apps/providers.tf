terraform {
  required_version = ">= 1.5.0"

  backend "gcs" {
    bucket = "tf-state-redis-monitoring-infra-vdubovyk"
    prefix = "env/stage/apps"
  }

  required_providers {
    google     = { source = "hashicorp/google", version = "~> 6.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 3.0" }
    helm       = { source = "hashicorp/helm", version = "~> 3.0" }
    kubectl    = { source = "gavinbunney/kubectl", version = "~> 1.14" }
  }
}

provider "google" {
  project = "redis-monitoring-service"
  region  = "europe-west3"
}

data "terraform_remote_state" "infra" {
  backend = "gcs"
  config = {
    bucket = "tf-state-redis-monitoring-infra-vdubovyk"
    prefix = "env/stage/infra"
  }
}

data "google_client_config" "provider" {}

data "google_container_cluster" "my_cluster" {
  name     = data.terraform_remote_state.infra.outputs.cluster_name
  location = data.terraform_remote_state.infra.outputs.cluster_location
}

provider "kubernetes" {
  host  = "https://${data.google_container_cluster.my_cluster.endpoint}"
  token = data.google_client_config.provider.access_token
  cluster_ca_certificate = base64decode(
    data.google_container_cluster.my_cluster.master_auth[0].cluster_ca_certificate,
  )
}

provider "helm" {
  kubernetes = {
    host  = "https://${data.google_container_cluster.my_cluster.endpoint}"
    token = data.google_client_config.provider.access_token
    cluster_ca_certificate = base64decode(
      data.google_container_cluster.my_cluster.master_auth[0].cluster_ca_certificate,)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "gke-gcloud-auth-plugin"
    }
  }
}

provider "kubectl" {
  host  = "https://${data.google_container_cluster.my_cluster.endpoint}"
  token = data.google_client_config.provider.access_token
  cluster_ca_certificate = base64decode(
    data.google_container_cluster.my_cluster.master_auth[0].cluster_ca_certificate,
  )
  load_config_file = false
}
