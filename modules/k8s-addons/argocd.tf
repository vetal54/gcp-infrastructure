# Argo CD via Helm (built-in ingress from the chart is disabled)
resource "helm_release" "argocd" {
  count = var.enable_argocd ? 1 : 0

  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = local.versions.argocd
  namespace        = "argocd"
  create_namespace = true

  values = [
    yamlencode({
      server = {
        ingress = {
          enabled = false
        }
        extraArgs = [
          "--insecure"
        ]
      }
    })
  ]

  depends_on = [helm_release.cert_manager]
}

# Custom native Ingress — uses the staging issuer
resource "kubernetes_ingress_v1" "argocd" {
  count = var.enable_argocd && var.enable_cert_manager ? 1 : 0

  metadata {
    name      = "argocd-ingress"
    namespace = "argocd"
    annotations = {
      "cert-manager.io/cluster-issuer"               = "letsencrypt-staging"
      "nginx.ingress.kubernetes.io/ssl-redirect"     = "true"
      "nginx.ingress.kubernetes.io/backend-protocol" = "HTTP"
    }
  }

  spec {
    ingress_class_name = "nginx"

    tls {
      secret_name = "argocd-server-tls"
      hosts       = ["argocd.vd-devops-tests.com"]
    }

    rule {
      host = "argocd.vd-devops-tests.com"
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "argocd-server"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.argocd,
    kubectl_manifest.letsencrypt_staging
  ]
}