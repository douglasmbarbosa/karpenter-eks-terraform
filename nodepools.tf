
# Nodepool destinado a instâncias on-demand de uso geral

resource "kubectl_manifest" "karpenter_on_demand_pool" {
  yaml_body = <<-YAML
    apiVersion: karpenter.sh/v1
    kind: NodePool
    metadata:
      name: on-demand-geral
    spec:
      weight: ${var.on_demand_pool_weight}
      disruption:
        consolidationPolicy: WhenEmptyOrUnderutilized
        consolidateAfter: 300s
        expireAfter: ${var.on_demand_pool_expire}
      limits:
        cpu: ${var.nodepool_cpu_limit}
        memory: ${var.nodepool_memory_limit}
      template:
        metadata:
          labels:
            type: on-demand-geral
        spec:
          nodeClassRef:
            group: karpenter.k8s.aws
            kind: EC2NodeClass
            name: default
          requirements:
            - key: karpenter.sh/capacity-type
              operator: In
              values: ["on-demand"]
            - key: kubernetes.io/arch
              operator: In
              values: ["amd64"]
            - key: karpenter.k8s.aws/instance-size
              operator: NotIn
              values: [nano, micro, small, medium]
            - key: karpenter.k8s.aws/instance-family
              operator: In
              values: ${jsonencode(var.nodepool_instance_families)}
            - key: topology.kubernetes.io/zone
              operator: In
              values: ["us-east-1a", "us-east-1b"]
  YAML
  depends_on = [
    helm_release.karpenter
  ]
}

# Nodepool destinado a instâncias spot de uso geral

resource "kubectl_manifest" "karpenter_spot_pool" {
  count = contains(["prd"], var.environment) ? 0 : 1
  yaml_body = <<-YAML
    apiVersion: karpenter.sh/v1
    kind: NodePool
    metadata:
      name: spot-geral
    spec:
      weight: ${var.spot_pool_weight}
      disruption:
        consolidationPolicy: WhenEmptyOrUnderutilized
        consolidateAfter: 300s
        expireAfter: ${var.spot_pool_expire}
      limits:
        cpu: ${var.nodepool_cpu_limit}
        memory: ${var.nodepool_memory_limit}
      template:
        metadata:
          labels:
            type: spot-geral
        spec:
          nodeClassRef:
            group: karpenter.k8s.aws
            kind: EC2NodeClass
            name: default
          requirements:
            - key: karpenter.sh/capacity-type
              operator: In
              values: ["spot"]
            - key: kubernetes.io/arch
              operator: In
              values: ["amd64"]
            - key: karpenter.k8s.aws/instance-size
              operator: NotIn
              values: [nano, micro, small, medium]
            - key: karpenter.k8s.aws/instance-family
              operator: In
              values: ${jsonencode(var.nodepool_instance_families)}
            - key: topology.kubernetes.io/zone
              operator: In
              values: ["us-east-1a", "us-east-1b"]
  YAML
  depends_on = [
    helm_release.karpenter
  ]
}

# Nodepool destinado ao uso de pipelines do Jenkins

resource "kubectl_manifest" "karpenter_pipelines_pool" {
  yaml_body = <<-YAML
    apiVersion: karpenter.sh/v1
    kind: NodePool
    metadata:
      name: jenkins-pipelines
    spec:
      disruption:
        consolidationPolicy: WhenEmptyOrUnderutilized
        consolidateAfter: 60s
        expireAfter: ${var.on_demand_pipeline_expire}
      limits:
        cpu: ${var.nodepool_cpu_limit}
        memory: ${var.nodepool_memory_limit}
      template:
        metadata:
          labels:
            type: jenkins-pipelines
        spec:
          nodeClassRef:
            group: karpenter.k8s.aws
            kind: EC2NodeClass
            name: default
          requirements:
            - key: karpenter.sh/capacity-type
              operator: In
              values: ["on-demand"]
            - key: kubernetes.io/arch
              operator: In
              values: ["amd64"]
            - key: karpenter.k8s.aws/instance-size
              operator: NotIn
              values: [nano, micro, small, medium]
            - key: karpenter.k8s.aws/instance-family
              operator: In
              values: ${jsonencode(var.nodepool_instance_families_pipelines)}
            - key: topology.kubernetes.io/zone
              operator: In
              values: ["us-east-1a", "us-east-1b"]
          taints:
            - key: "jenkins-pipelines"
              value: "true"
              effect: "NoSchedule"
  YAML
  depends_on = [
    helm_release.karpenter
  ]
}

resource "kubectl_manifest" "karpenter_spot_lowcost_pool" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  yaml_body = <<-YAML
    apiVersion: karpenter.sh/v1
    kind: NodePool
    metadata:
      name: spot-lowcost
    spec:
      weight: ${var.spot_lowcost_pool_weight}
      kubelet:
        maxPods: 17
      disruption:
        consolidationPolicy: WhenEmptyOrUnderutilized
        consolidateAfter: 300s
        expireAfter: ${var.spot_lowcost_pool_expire}
      limits:
        cpu: ${var.nodepool_cpu_limit}
        memory: ${var.nodepool_memory_limit}
      template:
        metadata:
          labels:
            type: spot-lowcost
        spec:
          nodeClassRef:
            group: karpenter.k8s.aws
            kind: EC2NodeClass
            name: default
          requirements:
            - key: karpenter.sh/capacity-type
              operator: In
              values: ["spot"]
            - key: kubernetes.io/arch
              operator: In
              values: ["amd64"]
            - key: karpenter.k8s.aws/instance-family
              operator: In
              values: ["t3.medium", "t3a.medium"]
            - key: topology.kubernetes.io/zone
              operator: In
              values: ["us-east-1a", "us-east-1b"]
  YAML
  depends_on = [
    helm_release.karpenter
  ]
}
