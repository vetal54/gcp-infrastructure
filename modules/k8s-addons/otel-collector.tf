resource "helm_release" "otel_collector" {
  count = var.enable_otel_collector ? 1 : 0

  name             = "otel-collector"
  repository       = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart            = "opentelemetry-collector"
  version          = local.versions.otel_collector
  namespace        = "observability"
  create_namespace = true

  values = [
    yamlencode({
      mode = "deployment"

      image = {
        repository = "otel/opentelemetry-collector-contrib"
      }

      ports = {
        metrics = {
          enabled     = true
          containerPort = 8889
          servicePort   = 8889
          protocol      = "TCP"
        }
      }

      config = {
        receivers = {
          otlp = {
            protocols = {
              grpc = { endpoint = "0.0.0.0:4317" }
              http = { endpoint = "0.0.0.0:4318" }
            }
          }
        }

        exporters = {
          prometheus = {
            endpoint = "0.0.0.0:8889"
          }
        }

        service = {
          pipelines = {
            metrics = {
              receivers = ["otlp"]
              exporters = ["prometheus"]
            }
          }
        }
      }

      serviceMonitor = {
        enabled = true
      }

      resources = {
        requests = {
          cpu    = "200m"
          memory = "400Mi"
        }
        limits = {
          cpu    = "500m"
          memory = "800Mi"
        }
      }
    })
  ]

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.kube_prometheus_stack
  ]
}