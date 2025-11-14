module "karpenter" {
  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "21.0.6"

  create                   = true
  cluster_name             = var.cluster_name
  create_iam_role          = false
  iam_role_name            = var.karpenter_iam_role_name
  iam_role_use_name_prefix = false
  node_iam_role_name       = var.karpenter_node_iam_role_name
  node_iam_role_use_name_prefix = false
  create_instance_profile  = true
  namespace                = var.karpenter_namespace

  node_iam_role_additional_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    AmazonEBSCSIDriverPolicy     = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
    AmazonEFSCSIDriverPolicy     = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
  }

  tags = var.tags
}
