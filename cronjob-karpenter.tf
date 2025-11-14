resource "kubernetes_service_account" "karpenter_lister" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  metadata {
    name      = "karpenter-lister-sa"
    namespace = "karpenter"
  }
}

resource "kubernetes_cluster_role" "karpenter_lister" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  metadata {
    name = "karpenter-lister-role"
  }

  rule {
    api_groups = ["*"]
    resources  = ["*"]
    verbs      = ["*"]
  }
}

resource "kubernetes_cluster_role_binding" "karpenter_lister" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  metadata {
    name = "karpenter-lister-rb"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.karpenter_lister[0].metadata[0].name
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.karpenter_lister[0].metadata[0].name
    namespace = kubernetes_service_account.karpenter_lister[0].metadata[0].namespace
  }
}

resource "kubernetes_cron_job_v1" "down_karpenter_instances" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  metadata {
    name      = "scale-down-karpenter-instances"
    namespace = "karpenter"
  }

  spec {
    schedule          = var.cron_disable_karpenter 
    concurrency_policy = "Allow"
    job_template {
      metadata {}
      spec {
        template {
          metadata {}
          spec {
            node_selector = {
              "eks.amazonaws.com/nodegroup" = var.node_selector
            }
            service_account_name = kubernetes_service_account.karpenter_lister[0].metadata[0].name
            container {
              name    = "kubectl"
              image   = "bitnamilegacy/kubectl:latest"
              command = ["/bin/sh", "-c"]
              args    = ["kubectl scale deployment karpenter -n karpenter --replicas=0; for node in $(kubectl get nodes -l karpenter.sh/nodepool -o jsonpath='{.items[*].metadata.name}'); do kubectl drain $node --force --ignore-daemonsets=false --delete-emptydir-data --disable-eviction=true; done"]
            }
            restart_policy = "OnFailure"
          }
        }
      }
    }
  }
}

resource "kubernetes_cron_job_v1" "scale_up_karpenter" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  metadata {
    name      = "scale-up-karpenter"
    namespace = "karpenter"
  }

  spec {
    schedule          = var.cron_enable_karpenter 
    concurrency_policy = "Allow"
    job_template {
      metadata {}
      spec {
        template {
          metadata {}
          spec {
            node_selector = {
              "eks.amazonaws.com/nodegroup" = var.node_selector
            }
            service_account_name = kubernetes_service_account.karpenter_lister[0].metadata[0].name
            container {
              name    = "kubectl"
              image   = "bitnamilegacy/kubectl:latest"
              command = ["/bin/sh", "-c"]
              args    = ["kubectl scale deployment karpenter -n karpenter --replicas=2 && kubectl delete pods --all --all-namespaces"]
            }
            restart_policy = "OnFailure"
          }
        }
      }
    }
  }
}
