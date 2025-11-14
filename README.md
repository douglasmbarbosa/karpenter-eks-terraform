# Implantação do Karpenter com Terraform em um Cluster EKS

Este projeto contém o código Terraform para implantar o Karpenter em um cluster Amazon EKS. O Karpenter é um provisionador de nós de código aberto e flexível, que melhora a eficiência e o custo dos clusters Kubernetes.

## Estrutura do Projeto

O projeto está estruturado para suportar múltiplos ambientes (desenvolvimento, homologação e produção) a partir da mesma base de código.

- **`main.tf`**: Define o módulo do Karpenter.
- **`variables.tf`**: Contém as variáveis utilizadas no projeto.
- **`providers.tf`**: Configura o provedor da AWS.
- **`iam.tf`**: Cria as roles e policies do IAM necessárias para o Karpenter.
- **`k8s-karpenter.tf`**: Implanta o Karpenter no cluster Kubernetes usando Helm.
- **`ec2nodeclass.tf`**: Define a classe de nós do EC2 para o Karpenter.
- **`data.tf`**: Obtém informações do cluster EKS e de outros recursos da AWS.
- **`nodepools.tf`**: Define os pools de nós do Karpenter.
- **`cronjob-karpenter.tf`**: Cria cronjobs para habilitar e desabilitar o Karpenter.
- **`lambda.tf`**: Cria uma função Lambda para remover instâncias do Karpenter.
- **`outputs.tf`**: Define os outputs do Terraform.
- **`json/`**: Contém a política do IAM do Karpenter em formato JSON.
- **`lambda/`**: Contém o código da função Lambda.
- **`yaml/`**: Contém os arquivos de valores do Helm para cada ambiente.
- **`*.tfbackend`**: Arquivos de configuração do backend do Terraform para cada ambiente.
- **`*.tfvars`**: Arquivos de variáveis do Terraform para cada ambiente.

## Pré-requisitos

- Um cluster Amazon EKS existente.
- `kubectl` configurado para se comunicar com o cluster.
- Terraform instalado.
- AWS CLI instalada e configurada com as credenciais apropriadas.

## Lógica dos Recursos

### IAM (`iam.tf`)

O Karpenter precisa de permissões para gerenciar instâncias EC2 em sua conta da AWS. Este arquivo cria uma role do IAM para o serviço do Karpenter e anexa as políticas necessárias. A role é configurada para ser assumida pelo service account do Karpenter no Kubernetes, usando o OIDC do EKS.

### Kubernetes (`k8s-karpenter.tf`)

Este arquivo usa o Helm para implantar o Karpenter no cluster. Ele implanta os CRDs (Custom Resource Definitions) do Karpenter e, em seguida, o próprio Karpenter. Os valores para a implantação do Helm são fornecidos pelos arquivos `yaml/values-karpenter-*.yaml`, permitindo configurações diferentes para cada ambiente.

### EC2 Node Class (`ec2nodeclass.tf`)

O `EC2NodeClass` é um recurso do Karpenter que define a configuração das instâncias EC2 que o Karpenter irá provisionar. Isso inclui a AMI, o tipo de volume, as sub-redes e os grupos de segurança.

### Nodepools (`nodepools.tf`)

Os `NodePools` definem os tipos de nós que o Karpenter pode provisionar. Eles incluem restrições como famílias de instâncias, limites de CPU e memória, e zonas de disponibilidade.

## Como Implantar em um Novo Cluster EKS

### 1. Configurar o Backend do Terraform

Para cada ambiente (dev, hml, prd), você precisará de um arquivo `.tfbackend`. Copie um dos arquivos existentes e modifique os seguintes valores:

- **`bucket`**: O nome do seu bucket S3 para armazenar o estado do Terraform.
- **`key`**: O caminho no bucket S3 onde o estado do Terraform será armazenado.
- **`region`**: A região da AWS onde o bucket S3 está localizado.
- **`profile`**: O perfil da AWS a ser usado.

### 2. Configurar as Variáveis do Ambiente

Para cada ambiente, você precisará de um arquivo `.tfvars`. Copie um dos arquivos existentes e modifique os seguintes valores:

- **`cluster_name`**: O nome do seu cluster EKS.
- **`aws_profile`**: O perfil da AWS a ser usado.
- **`node_class_ami_id`**: O ID da AMI a ser usada para os nós do Karpenter.
- **`node_selector`**: O seletor do grupo de nós do EKS.
- **`project`**: O nome do seu projeto.

### 3. Configurar os Valores do Helm

Nos arquivos `yaml/values-karpenter-*.yaml`, modifique o valor de `eks.amazonaws.com/nodegroup` para o nome do seu grupo de nós do EKS.

### 4. Inicializar e Aplicar o Terraform

Depois de configurar os arquivos de backend e variáveis, você pode inicializar e aplicar o Terraform para cada ambiente.

**Para o ambiente de desenvolvimento:**

```bash
terraform init -backend-config=dev.tfbackend
terraform apply -var-file=dev.tfvars
```

**Para o ambiente de homologação:**

```bash
terraform init -backend-config=hml.tfbackend
terraform apply -var-file=hml.tfvars
```

**Para o ambiente de produção:**

```bash
terraform init -backend-config=prd.tfbackend
terraform apply -var-file=prd.tfvars
```

## Conclusão

Este projeto fornece uma base sólida para implantar e gerenciar o Karpenter em um cluster EKS. A estrutura modular e o uso de variáveis e backends separados por ambiente permitem uma implantação flexível e escalável.
