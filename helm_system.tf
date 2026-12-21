resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  namespace        = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.cert_manager_version
  create_namespace = true
  wait             = true

  set = [
    {
      name  = "crds.enabled"
      value = "true"
    },
    {
      name  = "crds.keep"
      value = "true"
    }
  ]
}

resource "helm_release" "reloader" {
  name             = "reloader"
  namespace        = "reloader"
  repository       = "https://stakater.github.io/stakater-charts"
  chart            = "reloader"
  version          = var.reloader_version
  create_namespace = true
  wait             = true
}

resource "helm_release" "longhorn" {
  count            = var.deploy_longhorn ? 1 : 0
  name             = "longhorn"
  namespace        = "longhorn-system"
  repository       = "https://charts.longhorn.io"
  chart            = "longhorn"
  version          = var.longhorn_version
  create_namespace = true
  wait             = true
}

resource "helm_release" "cnpg" {
  name       = "cnpg"
  namespace  = "cnpg-system"
  repository = "https://cloudnative-pg.github.io/charts"
  chart      = "cloudnative-pg"
  version    = var.cnpg_version

  create_namespace = true

  set = [{
    name  = "config.clusterWide"
    value = "false"
  }]
}

resource "helm_release" "opensearch" {
  name       = "opensearch"
  namespace  = "opensearch"
  repository = "https://opensearch-project.github.io/helm-charts"
  chart      = "opensearch"
  version    = "3.5.0"

  create_namespace = true

  values = [file("${path.module}/values-opensearch.yaml")]
}

resource "helm_release" "valkey" {
  name       = "valkey"
  namespace  = "valkey"
  repository = "https://valkey.io/valkey-helm/"
  chart      = "valkey"
  version    = var.valkey_version

  create_namespace = true

  values = [file("${path.module}/values-valkey.yaml")]

  set = var.valkey_storage_class != "" ? [{
    name  = "persistence.storageClass"
    value = var.valkey_storage_class
  }] : []
}

resource "helm_release" "postgres" {
  name       = "postgres"
  namespace  = "cnpg-system"
  repository = var.helm_repository
  chart      = "crczp-postgres"
  values     = [file(var.postgres_value_file)]

  set = [{
    name  = "cluster.superuserPassword"
    value = random_password.postgres_superadmin_password.result
  }]

  depends_on = [
    helm_release.cnpg
  ]
}
