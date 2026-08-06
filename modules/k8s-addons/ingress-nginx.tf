# NGINX Ingress Controller
resource "helm_release" "nginx_ingress" {
  count = var.enable_ingress_nginx ? 1 : 0

  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = local.versions.ingress_nginx
  namespace        = "ingress-nginx"
  create_namespace = true

  values = [
    yamlencode({
      controller = {
        publishService = {
          enabled = true
        }
        service = {
          externalTrafficPolicy = "Local"
        }
      }
    })
  ]
}