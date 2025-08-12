#!/bin/bash

# Simplified Deployment Script for Alexa ChatGPT Integration
# This script provides step-by-step instructions for manual deployment

set -e

echo "🚀 Simplified Deployment for Alexa ChatGPT Integration"
echo "======================================================"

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

# Check environment variables
if [ -z "$ALEXA_API_KEY" ]; then
    print_warning "ALEXA_API_KEY not set. You'll need to configure this manually."
fi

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
        print_error "EB CLI is not installed. Please install it first: brew install aws-elasticbeanstalk"
        exit 1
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

# Manual deployment instructions
manual_deployment_instructions() {
    echo
    echo "=========================================="
    echo "📋 MANUAL DEPLOYMENT INSTRUCTIONS"
    echo "=========================================="
    echo
    print_step "Step 1: Initialize Elastic Beanstalk"
    echo "cd java-backend-springboot"
    echo "eb init"
    echo "  - Application name: ${PROJECT_NAME}"
    echo "  - Platform: Java (corretto-17)"
    echo "  - Region: ${AWS_REGION}"
    echo "  - CodeCommit: No"
    echo "  - SSH: No"
    echo
    print_step "Step 2: Create Environment"
    echo "eb create ${ENVIRONMENT_NAME}"
    echo "  - Instance type: t3.micro"
    echo "  - Single instance: Yes"
    echo "  - Environment variables: AWS_REGION=${AWS_REGION}, ALEXA_API_KEY=YOUR_API_KEY"
    echo
    print_step "Step 3: Deploy Application"
    echo "eb deploy"
    echo
    print_step "Step 4: Get Application URL"
    echo "eb status"
    echo "  - Copy the CNAME value"
    echo
    print_step "Step 5: Deploy Lambda Function"
    echo "cd alexa-skill-nodejs"
    echo "npm install"
    echo "zip -r alexa-skill.zip . -x 'node_modules/*' '*.git*'"
    echo "aws lambda create-function \\"
    echo "  --function-name ${LAMBDA_FUNCTION} \\"
    echo "  --runtime nodejs18.x \\"
    echo "  --role arn:aws:iam::${AWS_ACCOUNT_ID}:role/lambda-execution-role \\"
    echo "  --handler index.handler \\"
    echo "  --zip-file fileb://alexa-skill.zip \\"
    echo "  --region ${AWS_REGION}"
    echo
    print_step "Step 6: Update Lambda Environment Variables"
    echo "aws lambda update-function-configuration \\"
    echo "  --function-name ${LAMBDA_FUNCTION} \\"
    echo "  --environment Variables='{BACKEND_HOST=YOUR_EB_URL,BACKEND_PORT=80,BACKEND_PROTOCOL=http,ALEXA_API_KEY=YOUR_GENERATED_API_KEY}' \\"
    echo "  --region ${AWS_REGION}"
    echo
    echo "=========================================="
    echo "🔗 USEFUL COMMANDS"
    echo "=========================================="
    echo
    echo "# Check EB status"
    echo "eb status"
    echo
    echo "# View EB logs"
    echo "eb logs"
    echo
    echo "# SSH into instance (if needed)"
    echo "eb ssh"
    echo
    echo "# Check Lambda function"
    echo "aws lambda get-function --function-name ${LAMBDA_FUNCTION}"
    echo
    echo "# Test backend"
    echo "curl -X POST http://YOUR_EB_URL/chat \\"
    echo "  -H 'Content-Type: application/json' \\"
    echo "  -d '{\"message\": \"Hello!\"}'"
    echo
    echo "=========================================="
    echo "🎯 NEXT STEPS"
    echo "=========================================="
    echo
    echo "1. Set environment variables:"
    echo "   export ALEXA_API_KEY='your-generated-api-key'"
    echo "   export AWS_BEDROCK_MODEL_ID='anthropic.claude-3-haiku-20240307-v1:0'"
    echo
    echo "2. Follow the manual deployment steps above"
    echo "3. Replace YOUR_EB_URL with the actual EB URL"
    echo "4. Replace YOUR_GENERATED_API_KEY with your actual API key"
    echo "5. Test the backend endpoints"
    echo "6. Create Alexa skill in Developer Console"
    echo "7. Use Lambda ARN: arn:aws:lambda:${AWS_REGION}:${AWS_ACCOUNT_ID}:function:${LAMBDA_FUNCTION}"
    echo
    echo "=========================================="
    echo "💰 ESTIMATED COST: ~$40-110/month"
    echo "=========================================="
}

# Main function
main() {
    print_status "Starting simplified deployment process..."
    
    check_prerequisites
    build_application
    manual_deployment_instructions
    
    print_status "🎉 Setup instructions provided!"
    print_status "Follow the manual steps above to complete deployment."
}

# Run main function
main "$@"

