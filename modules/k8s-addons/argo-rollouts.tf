# Argo Rollouts — needed because the app chart uses `kind: Rollout`
# (blue-green deployment strategy), which is a separate controller from ArgoCD itself
resource "helm_release" "argo_rollouts" {
  count = var.enable_argo_rollouts ? 1 : 0

  name             = "argo-rollouts"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-rollouts"
  version          = local.versions.argo_rollouts
  namespace        = "argo-rollouts"
  create_namespace = true
}