#!/bin/bash

# Alexa ChatGPT Integration Deployment Script
set -e

echo "🚀 Starting deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Docker is installed
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Maven is installed
    if ! command -v mvn &> /dev/null; then
        print_error "Maven is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Node.js is installed
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed. Please install it first."
        exit 1
    fi
    
    print_status "All prerequisites are met!"
}

# Build Spring Boot backend
build_backend() {
    print_status "Building Spring Boot backend..."
    cd java-backend-springboot
    
    # Clean and build
    mvn clean package -DskipTests
    
    # Build Docker image
    docker build -t alexa-chatgpt-backend:latest .
    
    cd ..
    print_status "Backend build completed!"
}

# Deploy backend
deploy_backend() {
    print_status "Deploying backend..."
    
    # Check if running locally or in cloud
    if [ "$DEPLOYMENT_TYPE" = "local" ]; then
        # Local deployment with Docker Compose
        docker-compose up -d backend
        print_status "Backend deployed locally at http://localhost:8080"
    else
        # Cloud deployment (ECS, EKS, etc.)
        print_warning "Cloud deployment not implemented yet. Please deploy manually."
        print_status "You can deploy to AWS ECS, EKS, or any other cloud platform."
    fi
}

# Deploy Alexa skill
deploy_alexa_skill() {
    print_status "Deploying Alexa skill..."
    cd alexa-skill-nodejs
    
    # Install dependencies
    npm install
    
    # Deploy using Alexa CLI
    if command -v ask &> /dev/null; then
        ask deploy
        print_status "Alexa skill deployed successfully!"
    else
        print_warning "Alexa CLI not found. Please install it with: npm install -g ask-cli"
        print_status "Then run: ask deploy"
    fi
    
    cd ..
}

# Test the deployment
test_deployment() {
    print_status "Testing deployment..."
    
    # Wait for backend to be ready
    sleep 10
    
    # Test health endpoint
    if curl -f http://localhost:8080/health > /dev/null 2>&1; then
        print_status "Backend health check passed!"
    else
        print_error "Backend health check failed!"
        exit 1
    fi
    
    # Test chat endpoint
    response=$(curl -s -X POST http://localhost:8080/chat \
        -H "Content-Type: application/json" \
        -d '{"message": "Hello, this is a test."}')
    
    if echo "$response" | grep -q "response"; then
        print_status "Chat endpoint test passed!"
    else
        print_error "Chat endpoint test failed!"
        exit 1
    fi
}

# Main deployment flow
main() {
    print_status "Starting Alexa ChatGPT Integration deployment..."
    
    # Set default deployment type
    DEPLOYMENT_TYPE=${DEPLOYMENT_TYPE:-local}
    
    check_prerequisites
    build_backend
    deploy_backend
    deploy_alexa_skill
    
    if [ "$DEPLOYMENT_TYPE" = "local" ]; then
        test_deployment
    fi
    
    print_status "Deployment completed successfully! 🎉"
    print_status "Backend URL: http://localhost:8080"
    print_status "Health check: http://localhost:8080/health"
    print_status "Alexa skill invocation: 'Alexa, ask AI Assistant [your question]'"
}

# Run main function
main "$@"

