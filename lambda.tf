# Empacota o código da função Lambda em um arquivo zip
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/stop_karpenter_instances.py"
  output_path = "${path.module}/lambda/stop_karpenter_instances.zip"
}

# IAM Role para a função Lambda
resource "aws_iam_role" "lambda_stop_karpenter" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  name = "lambda_stop_karpenter_role"

  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy para a função Lambda
resource "aws_iam_policy" "lambda_stop_karpenter_policy" {
  count = contains(["hml", "prd"], var.environment) ? 0 : 1
  name        = "lambda_stop_karpenter_policy"
  description = "IAM policy for Lambda to stop Karpenter instances"

  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action   = [
          "ec2:DescribeInstances",
          "ec2:TerminateInstances"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Anexa a policy à role
resource "aws_iam_role_policy_attachment" "lambda_stop_karpenter_attach" {
  count      = contains(["hml", "prd"], var.environment) ? 0 : 1
  role       = aws_iam_role.lambda_stop_karpenter[0].name
  policy_arn = aws_iam_policy.lambda_stop_karpenter_policy[0].arn
}

# Recurso da Função Lambda
resource "aws_lambda_function" "stop_karpenter_instances" {
  count            = contains(["hml", "prd"], var.environment) ? 0 : 1
  function_name    = "stop_karpenter_instances"
  role             = aws_iam_role.lambda_stop_karpenter[0].arn
  handler          = "stop_karpenter_instances.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 30

  
  tags = {
    Name = "StopKarpenterInstances"
  }
}

# Regra do CloudWatch Events (EventBridge) para agendamento
resource "aws_cloudwatch_event_rule" "schedule_stop_karpenter" {
  count               = contains(["hml", "prd"], var.environment) ? 0 : 1
  name                = "schedule_stop_karpenter_instances"
  description         = "Triggers Lambda to stop Karpenter instances at midnight Mon-Fri"
  schedule_expression = var.cron_lambda_delete_instances
}

# Alvo da regra do CloudWatch Events
resource "aws_cloudwatch_event_target" "lambda_target" {
  count     = contains(["hml", "prd"], var.environment) ? 0 : 1
  rule      = aws_cloudwatch_event_rule.schedule_stop_karpenter[0].name
  target_id = "StopKarpenterInstancesLambda"
  arn       = aws_lambda_function.stop_karpenter_instances[0].arn
}

# Permissão para o CloudWatch Events invocar a Lambda
resource "aws_lambda_permission" "allow_cloudwatch" {
  count         = contains(["hml", "prd"], var.environment) ? 0 : 1
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.stop_karpenter_instances[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.schedule_stop_karpenter[0].arn
}
