#!/bin/bash

# Test script for Alexa ChatGPT Integration
set -e

echo "🧪 Testing Alexa ChatGPT Integration..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[TEST]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Test backend health
test_backend_health() {
    print_status "Testing backend health endpoint..."
    
    response=$(curl -s http://localhost:8080/health)
    
    if echo "$response" | grep -q "healthy"; then
        print_status "✅ Backend health check passed"
        echo "Response: $response"
    else
        print_error "❌ Backend health check failed"
        echo "Response: $response"
        return 1
    fi
}

# Test chat endpoint
test_chat_endpoint() {
    print_status "Testing chat endpoint..."
    
    test_message="What is artificial intelligence?"
    response=$(curl -s -X POST http://localhost:8080/chat \
        -H "Content-Type: application/json" \
        -d "{\"message\": \"$test_message\"}")
    
    if echo "$response" | grep -q "response"; then
        print_status "✅ Chat endpoint test passed"
        echo "Response: $response" | jq '.' 2>/dev/null || echo "Response: $response"
    else
        print_error "❌ Chat endpoint test failed"
        echo "Response: $response"
        return 1
    fi
}

# Test with MCP token
test_with_mcp_token() {
    print_status "Testing chat endpoint with MCP token..."
    
    test_message="Hello with MCP token"
    response=$(curl -s -X POST http://localhost:8080/chat \
        -H "Content-Type: application/json" \
        -H "x-mcp-token: test-token" \
        -d "{\"message\": \"$test_message\"}")
    
    if echo "$response" | grep -q "mcp_token_present"; then
        print_status "✅ MCP token test passed"
        echo "Response: $response" | jq '.' 2>/dev/null || echo "Response: $response"
    else
        print_warning "⚠️ MCP token test - token not detected in response"
        echo "Response: $response"
    fi
}

# Test error handling
test_error_handling() {
    print_status "Testing error handling..."
    
    # Test with empty message
    response=$(curl -s -X POST http://localhost:8080/chat \
        -H "Content-Type: application/json" \
        -d '{"message": ""}')
    
    if echo "$response" | grep -q "error"; then
        print_status "✅ Error handling test passed"
        echo "Response: $response"
    else
        print_error "❌ Error handling test failed"
        echo "Response: $response"
        return 1
    fi
}

# Test Alexa skill configuration
test_alexa_config() {
    print_status "Testing Alexa skill configuration..."
    
    if [ -f "alexa-skill-nodejs/package.json" ]; then
        print_status "✅ Alexa skill package.json found"
    else
        print_error "❌ Alexa skill package.json not found"
        return 1
    fi
    
    if [ -f "alexa-skill-nodejs/skill-package/skill.json" ]; then
        print_status "✅ Alexa skill manifest found"
    else
        print_error "❌ Alexa skill manifest not found"
        return 1
    fi
    
    if [ -f "alexa-skill-nodejs/skill-package/interactionModels/custom/en-US.json" ]; then
        print_status "✅ Alexa skill interaction model found"
    else
        print_error "❌ Alexa skill interaction model not found"
        return 1
    fi
}

# Test Docker configuration
test_docker_config() {
    print_status "Testing Docker configuration..."
    
    if [ -f "java-backend-springboot/Dockerfile" ]; then
        print_status "✅ Backend Dockerfile found"
    else
        print_error "❌ Backend Dockerfile not found"
        return 1
    fi
    
    if [ -f "docker-compose.yml" ]; then
        print_status "✅ Docker Compose file found"
    else
        print_error "❌ Docker Compose file not found"
        return 1
    fi
}

# Test AWS configuration
test_aws_config() {
    print_status "Testing AWS configuration..."
    
    if command -v aws &> /dev/null; then
        print_status "✅ AWS CLI found"
        
        # Check if AWS credentials are configured
        if aws sts get-caller-identity &> /dev/null; then
            print_status "✅ AWS credentials configured"
            aws sts get-caller-identity --query 'Account' --output text
        else
            print_warning "⚠️ AWS credentials not configured"
        fi
    else
        print_warning "⚠️ AWS CLI not found"
    fi
}

# Main test function
main() {
    echo "Starting comprehensive tests..."
    
    # Test configuration files
    test_alexa_config
    test_docker_config
    test_aws_config
    
    # Test backend (only if it's running)
    if curl -f http://localhost:8080/health &> /dev/null; then
        test_backend_health
        test_chat_endpoint
        test_with_mcp_token
        test_error_handling
    else
        print_warning "⚠️ Backend not running. Start it with: ./deploy.sh"
    fi
    
    echo ""
    print_status "🎉 All tests completed!"
    print_status "If you see any errors, please check the setup instructions in README.md"
}

# Run main function
main "$@"

