#!/bin/bash

# Setup Environment Variables for Alexa AI Assistant
# This script helps users configure the required environment variables

set -e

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

echo "🔧 Environment Variables Setup for Alexa AI Assistant"
echo "======================================================"

# Check if template files exist
if [ ! -f "environment-variables.template" ]; then
    print_error "environment-variables.template not found!"
    exit 1
fi

# Copy template files if they don't exist
print_step "Setting up environment files..."

if [ ! -f ".env" ]; then
    cp environment-variables.template .env
    print_status "Created .env from template"
else
    print_warning ".env already exists, skipping copy"
fi

if [ ! -f "alexa-skill-nodejs/.env" ]; then
    cp alexa-skill-nodejs/lambda-env.template alexa-skill-nodejs/.env
    print_status "Created alexa-skill-nodejs/.env from template"
else
    print_warning "alexa-skill-nodejs/.env already exists, skipping copy"
fi

if [ ! -f "java-backend-springboot/.ebextensions/01-port.config" ]; then
    cp java-backend-springboot/.ebextensions/01-port.config.template java-backend-springboot/.ebextensions/01-port.config
    print_status "Created java-backend-springboot/.ebextensions/01-port.config from template"
else
    print_warning "java-backend-springboot/.ebextensions/01-port.config already exists, skipping copy"
fi

echo
print_step "Getting your AWS Account ID..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text 2>/dev/null || echo "NOT_CONFIGURED")

if [ "$AWS_ACCOUNT_ID" = "NOT_CONFIGURED" ]; then
    print_error "AWS CLI not configured. Run 'aws configure' first."
    exit 1
fi

print_status "AWS Account ID: $AWS_ACCOUNT_ID"

echo
print_step "Generating API Key..."
# Generate a secure API key
API_KEY=$(openssl rand -base64 32 2>/dev/null || echo "$(date | md5sum | cut -d' ' -f1)")
print_status "Generated API Key: $API_KEY"

echo
print_step "Updating configuration files with your values..."

# Use a safer approach with temporary files to avoid sed delimiter issues
# Update .env file
cp .env .env.tmp
sed "s/YOUR_ACCOUNT_ID_HERE/$AWS_ACCOUNT_ID/g" .env.tmp > .env.tmp2
sed "s|YOUR_GENERATED_API_KEY_HERE|$API_KEY|g" .env.tmp2 > .env
rm .env.tmp .env.tmp2
print_status "Updated .env file"

# Update alexa-skill-nodejs/.env
cp alexa-skill-nodejs/.env alexa-skill-nodejs/.env.tmp
sed "s|YOUR_GENERATED_API_KEY_HERE|$API_KEY|g" alexa-skill-nodejs/.env.tmp > alexa-skill-nodejs/.env
rm alexa-skill-nodejs/.env.tmp
print_status "Updated alexa-skill-nodejs/.env file"

# Update EB config
cp java-backend-springboot/.ebextensions/01-port.config java-backend-springboot/.ebextensions/01-port.config.tmp
sed "s/YOUR_AWS_REGION_HERE/eu-central-1/g" java-backend-springboot/.ebextensions/01-port.config.tmp > java-backend-springboot/.ebextensions/01-port.config.tmp2
sed "s|YOUR_API_KEY_HERE|$API_KEY|g" java-backend-springboot/.ebextensions/01-port.config.tmp2 > java-backend-springboot/.ebextensions/01-port.config
rm java-backend-springboot/.ebextensions/01-port.config.tmp java-backend-springboot/.ebextensions/01-port.config.tmp2
print_status "Updated Elastic Beanstalk configuration"

# Update skill.json
cp alexa-skill-nodejs/skill-package/skill.json alexa-skill-nodejs/skill-package/skill.json.tmp
sed "s/YOUR_REGION/eu-central-1/g" alexa-skill-nodejs/skill-package/skill.json.tmp > alexa-skill-nodejs/skill-package/skill.json.tmp2
sed "s/YOUR_ACCOUNT_ID/$AWS_ACCOUNT_ID/g" alexa-skill-nodejs/skill-package/skill.json.tmp2 > alexa-skill-nodejs/skill-package/skill.json
rm alexa-skill-nodejs/skill-package/skill.json.tmp alexa-skill-nodejs/skill-package/skill.json.tmp2
print_status "Updated Alexa skill configuration"

# Clean up any remaining temporary files
rm -f *.tmp *.tmp2 alexa-skill-nodejs/*.tmp alexa-skill-nodejs/*.tmp2 java-backend-springboot/.ebextensions/*.tmp java-backend-springboot/.ebextensions/*.tmp2 alexa-skill-nodejs/skill-package/*.tmp alexa-skill-nodejs/skill-package/*.tmp2

echo
echo "=========================================="
echo "✅ SETUP COMPLETE!"
echo "=========================================="
echo
print_status "Your environment is now configured with:"
echo "  - AWS Account ID: $AWS_ACCOUNT_ID"
echo "  - AWS Region: eu-central-1"
echo "  - Generated API Key: $API_KEY"
echo "  - Bedrock Model: Claude 3 Haiku"
echo
print_warning "IMPORTANT: Keep your API key secure!"
echo
echo "📋 NEXT STEPS:"
echo "1. Run: ./deploy-simple.sh"
echo "2. Follow the deployment instructions"
echo "3. Update BACKEND_HOST in alexa-skill-nodejs/.env after EB deployment"
echo
echo "🔒 SECURITY NOTE:"
echo "Your API key has been saved to configuration files."
echo "Never commit these files to version control!"
echo
