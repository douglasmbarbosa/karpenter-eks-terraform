import boto3
import os


def lambda_handler(event, context):
    """
    Esta função Lambda encerra (terminate) as instâncias EC2 que são gerenciadas pelo Karpenter.
    Ela identifica as instâncias com a tag 'karpenter.sh/nodepool' e que estão no estado 'running'.
    """
    ec2 = boto3.client('ec2', region_name=os.environ.get('AWS_REGION', 'us-east-1'))    
    # Filtros para buscar as instâncias do Karpenter
    filters = [
        {
            'Name': 'instance-state-name',
            'Values': ['running']
        },
        {
            'Name': 'tag-key',
            'Values': ['karpenter.sh/nodepool']
        }
    ]
    try:
        # Descreve as instâncias que correspondem aos filtros
        response = ec2.describe_instances(Filters=filters)   
        instance_ids_to_stop = []
        reservations = response.get('Reservations', [])
        if not reservations:
            print("Nenhuma instância do Karpenter em execução encontrada para encerrar.")
            return {
                'statusCode': 200,
                'body': 'Nenhuma instância do Karpenter em execução encontrada.'
            }

        for reservation in reservations:
            for instance in reservation.get('Instances', []):
                instance_id = instance.get('InstanceId')
                if instance_id:
                    instance_ids_to_stop.append(instance_id)

        if not instance_ids_to_stop:
            print("Nenhuma instância do Karpenter em execução encontrada para encerrar.")
            return {
                'statusCode': 200,
                'body': 'Nenhuma instância do Karpenter em execução encontrada.'
            }

        # Encerra as instâncias encontradas
        print(f"Encerrando as seguintes instâncias do Karpenter: {', '.join(instance_ids_to_stop)}")
        ec2.terminate_instances(InstanceIds=instance_ids_to_stop)
        print(f"Comando de encerramento enviado para {len(instance_ids_to_stop)} instância(s).")
        return {
            'statusCode': 200,
            'body': f"Comando de encerramento enviado com sucesso para as instâncias: {', '.join(instance_ids_to_stop)}"
        }

    except Exception as e:
        print(f"Ocorreu um erro: {str(e)}")
        return {
            'statusCode': 500,
            'body': f"Erro ao tentar encerrar as instâncias: {str(e)}"
        }
