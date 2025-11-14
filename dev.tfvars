environment = "dev"
cluster_name = "your-eks-cluster-name" # Altere para o nome do seu cluster EKS
aws_profile  = "your-aws-profile"      # Altere para o seu perfil da AWS
aws_region   = "us-east-1"

# Valores para o ambiente de desenvolvimento do Karpenter
karpenter_iam_role_name      = "karpenter-role"
karpenter_node_iam_role_name = "karpenter-node-role"
karpenter_namespace          = "karpenter"
karpenter_crd_version        = "1.6.1"
nodepool_name                = "on-demand-geral"
nodepool_cpu_limit           = "32"
nodepool_memory_limit        = "64Gi"
nodepool_availability_zones  = ["us-east-1a", "us-east-1b"]
node_class_ami_id            = "your-ami-id" # Altere para o ID da sua AMI
node_class_volume_size       = "50Gi"
karpenter_version          = "1.6.1"
nodepool_consolidate_after = "300s"
nodepool_expire_after      = "72h"
nodepool_instance_families = ["t3", "t3a", "m5", "m5a", "m6i", "m7i", "c5", "c5a", "c6i", "c6a", "c7i", "r5", "r5a", "r6i", "r6a"]
nodepool_instance_families_pipelines = ["m5", "m5a", "m6i", "m7i", "c5", "c5a", "c6i", "c6a", "c7i", "r5", "r5a", "r6i", "r6a"]
node_class_ami_family      = "Custom"
node_class_volume_type     = "gp3"
node_selector = "your-eks-node-group-selector" # Altere para o seletor do seu grupo de nós do EKS

#Programação cronjobs

cron_disable_karpenter = "5 2 * * 2-6"
cron_enable_karpenter = "10 10 * * 1-5"
cron_lambda_delete_instances = "cron(15 2 ? * TUE-SAT *)"

tags = {
  iac         = "yes"
  created_by  = "terraform"
  enviroment  = "dev"
  department  = "infra"
  project     = "your-project-name" # Altere para o nome do seu projeto
  service     = "karpenter"
  region      = "us-east-1"
}

on_demand_pool_weight    = 1
spot_pool_weight         = 2
spot_lowcost_pool_weight = 3


on_demand_pool_expire    = "72h"
spot_pool_expire         = "72h"
spot_lowcost_pool_expire = "72h"
on_demand_pipeline_expire = "2h"
