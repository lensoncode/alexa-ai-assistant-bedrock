#!/bin/bash

# Elastic Beanstalk Deployment Script for Alexa ChatGPT Integration
set -e

echo "🚀 Starting Elastic Beanstalk deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Configuration
AWS_REGION=${AWS_REGION:-eu-central-1}
PROJECT_NAME="alexa-chatgpt-backend"
ENVIRONMENT_NAME="${PROJECT_NAME}-prod"
LAMBDA_FUNCTION="alexa-chatgpt-skill"

# Environment variables (user should set these)
ALEXA_API_KEY=${ALEXA_API_KEY:-""}
AWS_BEDROCK_MODEL_ID=${AWS_BEDROCK_MODEL_ID:-"anthropic.claude-3-haiku-20240307-v1:0"}

# Get AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

print_status "AWS Account ID: $AWS_ACCOUNT_ID"
print_status "AWS Region: $AWS_REGION"
print_status "Project Name: $PROJECT_NAME"

# Check prerequisites
check_prerequisites() {
    print_step "Checking prerequisites..."
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check Maven
    if ! command -v mvn &> /dev/null; then
        print_error "Maven is not installed. Please install it first."
        exit 1
    fi
    
    # Check Java
    if ! command -v java &> /dev/null; then
        print_error "Java is not installed. Please install it first."
        exit 1
    fi
    
    # Check EB CLI
    if ! command -v eb &> /dev/null; then
        print_warning "EB CLI not found. Installing..."
        brew install aws-elasticbeanstalk
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS credentials not configured. Run 'aws configure' first."
        exit 1
    fi
    
    print_status "All prerequisites are met!"
}

# Build Spring Boot application
build_application() {
    print_step "Building Spring Boot application..."
    
    cd java-backend-springboot
    
    # Clean and build
    mvn clean package -DskipTests
    
    if [ ! -f "target/alexa-chatgpt-backend-1.0.0.jar" ]; then
        print_error "JAR file not found. Build failed."
        exit 1
    fi
    
    print_status "Application built successfully!"
    cd ..
}

# Initialize Elastic Beanstalk application
init_elastic_beanstalk() {
    print_step "Initializing Elastic Beanstalk application..."
    
    cd java-backend-springboot
    
    # Check if .elasticbeanstalk directory exists
    if [ ! -d ".elasticbeanstalk" ]; then
        print_status "Initializing new EB application..."
        
        # Initialize EB application
        eb init ${PROJECT_NAME} \
            --platform corretto-17 \
            --region ${AWS_REGION}
    else
        print_status "EB application already initialized"
    fi
    
    cd ..
}

# Create Elastic Beanstalk environment
create_environment() {
    print_step "Creating Elastic Beanstalk environment..."
    
    cd java-backend-springboot
    
    # Check if environment exists
    if ! eb status ${ENVIRONMENT_NAME} &> /dev/null; then
        print_status "Creating new environment..."
        
        # Create environment
        eb create ${ENVIRONMENT_NAME} \
            --instance-type t3.micro \
            --single \
            --envvars AWS_REGION=${AWS_REGION}
    else
        print_status "Environment already exists"
    fi
    
    cd ..
}

# Deploy to Elastic Beanstalk
deploy_to_eb() {
    print_step "Deploying to Elastic Beanstalk..."
    
    cd java-backend-springboot
    
    # Deploy the application
    eb deploy ${ENVIRONMENT_NAME}
    
    # Get the application URL
    EB_URL=$(eb status ${ENVIRONMENT_NAME} | grep CNAME | awk '{print $2}')
    
    if [ -z "$EB_URL" ]; then
        print_error "Failed to get EB URL"
        exit 1
    fi
    
    print_status "Deployed successfully!"
    print_status "EB URL: ${EB_URL}"
    
    # Save URL for later use
    echo ${EB_URL} > ../.eb-url
    
    cd ..
}

# Create IAM role for Lambda
create_lambda_role() {
    print_step "Creating Lambda execution role..."
    
    # Create Lambda execution role
    aws iam create-role \
        --role-name lambda-execution-role \
        --assume-role-policy-document '{
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Effect": "Allow",
                    "Principal": {
                        "Service": "lambda.amazonaws.com"
                    },
                    "Action": "sts:AssumeRole"
                }
            ]
        }' 2>/dev/null || print_warning "Role lambda-execution-role already exists"
    
    # Attach Lambda Basic Execution Role policy
    aws iam attach-role-policy \
        --role-name lambda-execution-role \
        --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole 2>/dev/null || true
    
    print_status "Lambda role created!"
}

# Deploy Lambda function
deploy_lambda() {
    print_step "Deploying Lambda function..."
    
    cd alexa-skill-nodejs
    
    # Install dependencies
    npm install
    
    # Create deployment package
    zip -r alexa-skill.zip . -x "node_modules/*" "*.git*"
    
    # Get EB URL
    EB_URL=$(cat ../.eb-url)
    
    # Create Lambda function
    aws lambda create-function \
        --function-name ${LAMBDA_FUNCTION} \
        --runtime nodejs18.x \
        --role arn:aws:iam::${AWS_ACCOUNT_ID}:role/lambda-execution-role \
        --handler index.handler \
        --zip-file fileb://alexa-skill.zip \
        --region ${AWS_REGION} 2>/dev/null || print_warning "Lambda function already exists"
    
    # Update environment variables
    aws lambda update-function-configuration \
        --function-name ${LAMBDA_FUNCTION} \
        --environment Variables="{BACKEND_HOST=${EB_URL},BACKEND_PORT=80,BACKEND_PROTOCOL=http,ALEXA_API_KEY=${ALEXA_API_KEY:-YOUR_GENERATED_API_KEY}}" \
        --region ${AWS_REGION}
    
    cd ..
    print_status "Lambda function deployed!"
}

# Test the deployment
test_deployment() {
    print_step "Testing deployment..."
    
    EB_URL=$(cat .eb-url)
    
    # Wait for application to be ready
    print_status "Waiting for application to be ready..."
    sleep 30
    
    # Test health endpoint
    if curl -f http://${EB_URL}/health > /dev/null 2>&1; then
        print_status "✅ Health check passed"
    else
        print_warning "⚠️ Health check failed - application might still be starting"
    fi
    
    # Test chat endpoint
    response=$(curl -s -X POST http://${EB_URL}/chat \
        -H "Content-Type: application/json" \
        -d '{"message": "Hello from Elastic Beanstalk!"}')
    
    if echo "$response" | grep -q "response"; then
        print_status "✅ Chat endpoint test passed"
        echo "Response: $response" | jq '.' 2>/dev/null || echo "Response: $response"
    else
        print_warning "⚠️ Chat endpoint test - response format unexpected"
        echo "Response: $response"
    fi
}

# Main deployment function
main() {
    print_status "Starting Elastic Beanstalk deployment for Alexa ChatGPT integration..."
    
    check_prerequisites
    build_application
    init_elastic_beanstalk
    create_environment
    deploy_to_eb
    create_lambda_role
    deploy_lambda
    test_deployment
    
    # Get final EB URL
    EB_URL=$(cat .eb-url)
    
    print_status "🎉 Elastic Beanstalk deployment completed successfully!"
    print_status ""
    print_status "📋 Deployment Summary:"
    print_status "  • Elastic Beanstalk Environment: ${ENVIRONMENT_NAME}"
    print_status "  • Application URL: ${EB_URL}"
    print_status "  • Lambda Function: ${LAMBDA_FUNCTION}"
    print_status ""
    print_status "🔗 Test your backend:"
    print_status "  curl -X POST http://${EB_URL}/chat \\"
    print_status "    -H \"Content-Type: application/json\" \\"
    print_status "    -d '{\"message\": \"Hello from Elastic Beanstalk!\"}'"
    print_status ""
    print_status "📝 Next steps:"
    print_status "  1. Configure Alexa skill with Lambda ARN:"
    print_status "     arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${LAMBDA_FUNCTION}"
    print_status "  2. Test the Alexa skill integration"
    print_status "  3. Set up monitoring and alerts"
    print_status "  4. Configure HTTPS (recommended for production)"
    print_status ""
    print_status "💰 Estimated monthly cost: ~$40-110"
}

# Run main function
main "$@"
