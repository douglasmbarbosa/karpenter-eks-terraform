resource "kubectl_manifest" "karpenter_node_class" {
  yaml_body = <<-YAML
    apiVersion: karpenter.k8s.aws/v1
    kind: EC2NodeClass
    metadata:
      name: default
    spec:
      amiFamily: Custom
      amiSelectorTerms:
        - id: ${var.node_class_ami_id}
      role: ${module.karpenter.instance_profile_name}
      detailedMonitoring: true
      metadataOptions:
        httpEndpoint: enabled
        httpProtocolIPv6: disabled
        httpPutResponseHopLimit: 2
        httpTokens: required
      blockDeviceMappings:
        - deviceName: /dev/xvda
          ebs:
            volumeSize: ${var.node_class_volume_size}
            volumeType: gp3
            encrypted: true
            deleteOnTermination: true
      subnetSelectorTerms:
        - tags:
            karpenter.sh/discovery: ${var.cluster_name}
      securityGroupSelectorTerms:
        - tags:
            karpenter.sh/discovery: ${var.cluster_name}
      tags:
        karpenter.sh/discovery: ${var.cluster_name}
      userData: |
        apiVersion: node.eks.aws/v1alpha1
        kind: NodeConfig
        spec:
          cluster:
            apiServerEndpoint: ${data.aws_eks_cluster.cluster.endpoint}
            certificateAuthority: ${data.aws_eks_cluster.cluster.certificate_authority[0].data}
            cidr: ${data.aws_eks_cluster.cluster.kubernetes_network_config[0].service_ipv4_cidr}
            name: ${var.cluster_name}
          kubelet:
            config:
              maxPods: 58
              clusterDNS:
                - ${cidrhost(data.aws_eks_cluster.cluster.kubernetes_network_config[0].service_ipv4_cidr, 10)}
  YAML

  depends_on = [
    helm_release.karpenter
  ]
}