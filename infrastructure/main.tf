terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
  
  backend "s3" {
    bucket = "commerce-proxi-ia-terraform-state"
    key    = "prod/terraform.tfstate"
    region = "eu-west-1"
    
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

# Configuration du provider AWS
provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "Commerce-Proxi-IA"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "Commerce Team"
    }
  }
}

# Variables globales
variable "aws_region" {
  description = "Région AWS pour le déploiement"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environnement de déploiement"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "commerce-proxi-ia"
}

variable "domain_name" {
  description = "Nom de domaine pour l'application"
  type        = string
  default     = "commerce-proxi-ia.example.com"
}

# Données globales
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "Commerce Team"
    CostCenter  = "Commerce-Automation"
  }
  
  name_prefix = "${var.project_name}-${var.environment}"
}

# Module VPC et réseau
module "vpc" {
  source = "./modules/vpc"
  
  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = "10.0.0.0/16"
  
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.10.0/24", "10.0.11.0/24"]
  
  tags = local.common_tags
}

# Module Cognito pour l'authentification
module "cognito" {
  source = "./modules/cognito"
  
  project_name = var.project_name
  environment  = var.environment
  domain_name  = var.domain_name
  
  tags = local.common_tags
}

# Module Aurora pour la base de données
module "aurora" {
  source = "./modules/aurora"
  
  project_name = var.project_name
  environment  = var.environment
  
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.vpc.database_security_group_id]
  
  tags = local.common_tags
}

# Module DynamoDB pour l'inventaire et les états
module "dynamodb" {
  source = "./modules/dynamodb"
  
  project_name = var.project_name
  environment  = var.environment
  
  tags = local.common_tags
}

# Module S3 pour le stockage
module "s3" {
  source = "./modules/s3"
  
  project_name = var.project_name
  environment  = var.environment
  domain_name  = var.domain_name
  
  tags = local.common_tags
}

# Module Lambda pour le backend
module "lambda" {
  source = "./modules/lambda"
  
  project_name = var.project_name
  environment  = var.environment
  
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.vpc.lambda_security_group_id]
  
  cognito_user_pool_id = module.cognito.user_pool_id
  aurora_cluster_id    = module.aurora.cluster_id
  dynamodb_table_names = module.dynamodb.table_names
  s3_bucket_name       = module.s3.bucket_name
  
  tags = local.common_tags
}

# Module API Gateway
module "api_gateway" {
  source = "./modules/api_gateway"
  
  project_name = var.project_name
  environment  = var.environment
  
  lambda_function_arns = module.lambda.function_arns
  cognito_user_pool_id = module.cognito.user_pool_id
  
  tags = local.common_tags
}

# Module CloudFront pour le frontend
module "cloudfront" {
  source = "./modules/cloudfront"
  
  project_name = var.project_name
  environment  = var.environment
  domain_name  = var.domain_name
  
  s3_bucket_id = module.s3.bucket_id
  api_gateway_url = module.api_gateway.api_url
  
  tags = local.common_tags
}

# Module WAF pour la sécurité
module "waf" {
  source = "./modules/waf"
  
  project_name = var.project_name
  environment  = var.environment
  
  cloudfront_distribution_id = module.cloudfront.distribution_id
  api_gateway_id            = module.api_gateway.api_id
  
  tags = local.common_tags
}

# Module EventBridge pour les événements
module "eventbridge" {
  source = "./modules/eventbridge"
  
  project_name = var.project_name
  environment  = var.environment
  
  lambda_function_arns = module.lambda.function_arns
  
  tags = local.common_tags
}

# Module Step Functions pour les workflows
module "step_functions" {
  source = "./modules/step_functions"
  
  project_name = var.project_name
  environment  = var.environment
  
  lambda_function_arns = module.lambda.function_arns
  
  tags = local.common_tags
}

# Module OpenSearch pour la recherche
module "opensearch" {
  source = "./modules/opensearch"
  
  project_name = var.project_name
  environment  = var.environment
  
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.vpc.opensearch_security_group_id]
  
  tags = local.common_tags
}

# Module monitoring et observabilité
module "monitoring" {
  source = "./modules/monitoring"
  
  project_name = var.project_name
  environment  = var.environment
  
  lambda_function_names = module.lambda.function_names
  api_gateway_id       = module.api_gateway.api_id
  
  tags = local.common_tags
}

# Outputs
output "api_url" {
  description = "URL de l'API Gateway"
  value       = module.api_gateway.api_url
}

output "frontend_url" {
  description = "URL du frontend CloudFront"
  value       = module.cloudfront.distribution_url
}

output "cognito_user_pool_id" {
  description = "ID du pool d'utilisateurs Cognito"
  value       = module.cognito.user_pool_id
}

output "aurora_cluster_endpoint" {
  description = "Endpoint du cluster Aurora"
  value       = module.aurora.cluster_endpoint
}

output "s3_bucket_name" {
  description = "Nom du bucket S3"
  value       = module.s3.bucket_name
}








