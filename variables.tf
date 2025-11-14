variable "environment" {
  description = "O ambiente onde o Karpenter será implantado (dev, hml, prd)."
  type        = string
}

variable "cluster_name" {
  description = "O nome do seu cluster EKS."
  type        = string
}

variable "aws_region" {
  description = "A região da AWS onde o cluster está localizado."
  type        = string
}

variable "aws_profile" {
  description = "A região da AWS onde o cluster está localizado."
  type        = string
}

variable "karpenter_version" {
  description = "A versão do Karpenter a ser instalada."
  type        = string
}

variable "karpenter_iam_role_name" {
  description = "Nome da IAM Role para o controller do Karpenter."
  type        = string
}

variable "karpenter_node_iam_role_name" {
  description = "Nome da IAM Role para os nós do Karpenter."
  type        = string
}

variable "karpenter_namespace" {
  description = "Namespace onde o Karpenter será instalado."
  type        = string
}

variable "karpenter_crd_version" {
  description = "Versão do chart Helm das CRDs do Karpenter."
  type        = string
}

variable "nodepool_name" {
  description = "Nome do NodePool do Karpenter."
  type        = string
}

variable "nodepool_consolidate_after" {
  description = "Tempo para consolidação do NodePool."
  type        = string
}

variable "nodepool_expire_after" {
  description = "Tempo para expiração dos nós do NodePool."
  type        = string
}

variable "nodepool_cpu_limit" {
  description = "Limite de CPU para o NodePool."
  type        = string
}

variable "nodepool_memory_limit" {
  description = "Limite de memória para o NodePool."
  type        = string
}

variable "nodepool_instance_families" {
  description = "Famílias de instâncias permitidas no NodePool."
  type        = list(string)
}

variable "nodepool_instance_families_pipelines" {
  description = "Famílias de instâncias permitidas no NodePool das pipelines."
  type        = list(string)
}

variable "nodepool_availability_zones" {
  description = "Zonas de disponibilidade para o NodePool."
  type        = list(string)
}

variable "node_class_ami_family" {
  description = "Família da AMI para os nós do Karpenter."
  type        = string
}

variable "node_class_ami_id" {
  description = "ID da AMI customizada para os nós do Karpenter."
  type        = string
}

variable "node_class_volume_size" {
  description = "Tamanho do volume EBS para os nós."
  type        = string
}

variable "node_class_volume_type" {
  description = "Tipo do volume EBS para os nós."
  type        = string
}

variable "tags" {
  description = "Tags padrão para os recursos."
  type        = map(string)
}

variable "cron_disable_karpenter" {
  description = "Programação de desligamento do karpenter no eks."
  type        = string
}

variable "cron_enable_karpenter" {
  description = "Programação de acionamento do karpenter no eks."
  type        = string
}

variable "cron_lambda_delete_instances" {
  description = "Programação de acionamento da lambda para deletar instâncias do Karpenter."
  type        = string
}

variable "node_selector" {
  description = "Seletor de nós para os pods do karpenter."
  type        = string
}

variable "on_demand_pool_weight" {
  description = "Peso do NodePool on-demand."
  type        = number
}

variable "spot_pool_weight" {
  description = "Peso do NodePool spot."
  type        = number
}

variable "spot_lowcost_pool_weight" {
  description = "Peso do NodePool spot de baixo custo."
  type        = number
}


variable "on_demand_pool_expire" {
  description = "Tempo de expiração dos nodes on-demand."
  type        = string
}

variable "spot_pool_expire" {
  description = "Tempo de expiração dos nodes spot."
  type        = string
}

variable "spot_lowcost_pool_expire" {
  description = "Tempo de expiração dos nodes spot de baixo custo."
  type        = string
}

variable "on_demand_pipeline_expire" {
  description = "Tempo de expiração dos nodes on demand de pipelines."
  type        = string
}
