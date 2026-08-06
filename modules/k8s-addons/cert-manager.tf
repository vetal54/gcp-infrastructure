# Cert Manager
resource "helm_release" "cert_manager" {
  count = var.enable_cert_manager ? 1 : 0

  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = local.versions.cert_manager
  namespace        = "cert-manager"
  create_namespace = true

  # Wait until all cert-manager pods are actually ready,
  # not just "created", before Terraform moves on
  wait    = true
  timeout = 300

  values = [
    yamlencode({
      installCRDs = true
    })
  ]

  depends_on = [helm_release.nginx_ingress]
}

# ClusterIssuer — STAGING (for testing, no rate limits from Let's Encrypt)
resource "kubectl_manifest" "letsencrypt_staging" {
  count = var.enable_cert_manager ? 1 : 0

  yaml_body = yamlencode({
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata   = { name = "letsencrypt-staging" }
    spec = {
      acme = {
        server = "https://acme-staging-v02.api.letsencrypt.org/directory"
        email  = var.acme_email
        privateKeySecretRef = {
          name = "letsencrypt-staging-account-key"
        }
        solvers = [{
          http01 = {
            ingress = { class = "nginx" }
          }
        }]
      }
    }
  })

  depends_on = [helm_release.cert_manager]
}