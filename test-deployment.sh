#!/bin/bash

# Deployment Tests for Alexa AI Assistant
# Tests deployment scripts and configuration

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[PASS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[FAIL]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

echo "🚀 Deployment Tests for Alexa AI Assistant"
echo "=============================================="

TEST_RESULTS=()

# Test 1: Prerequisites Check
print_info "Test 1: Prerequisites Check"
MISSING_TOOLS=()

if ! command -v java &> /dev/null; then
    MISSING_TOOLS+=("java")
fi

if ! command -v mvn &> /dev/null; then
    MISSING_TOOLS+=("maven")
fi

if ! command -v node &> /dev/null; then
    MISSING_TOOLS+=("node")
fi

if ! command -v npm &> /dev/null; then
    MISSING_TOOLS+=("npm")
fi

if ! command -v aws &> /dev/null; then
    MISSING_TOOLS+=("aws-cli")
fi

if [ ${#MISSING_TOOLS[@]} -eq 0 ]; then
    print_status "All required tools are installed"
    TEST_RESULTS+=("prerequisites:PASS")
else
    print_error "Missing tools: ${MISSING_TOOLS[*]}"
    TEST_RESULTS+=("prerequisites:FAIL")
fi

# Test 2: Java Version Check
print_info "Test 2: Java Version Check"
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2)
    JAVA_MAJOR=$(echo "$JAVA_VERSION" | cut -d'.' -f1)
    
    if [ "$JAVA_MAJOR" -ge 17 ]; then
        print_status "Java version is compatible: $JAVA_VERSION"
        TEST_RESULTS+=("java_version:PASS")
    else
        print_error "Java version too old: $JAVA_VERSION (need 17+)"
        TEST_RESULTS+=("java_version:FAIL")
    fi
else
    print_error "Java not found"
    TEST_RESULTS+=("java_version:FAIL")
fi

# Test 3: Node.js Version Check
print_info "Test 3: Node.js Version Check"
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version | sed 's/v//')
    NODE_MAJOR=$(echo "$NODE_VERSION" | cut -d'.' -f1)
    
    if [ "$NODE_MAJOR" -ge 18 ]; then
        print_status "Node.js version is compatible: $NODE_VERSION"
        TEST_RESULTS+=("node_version:PASS")
    else
        print_error "Node.js version too old: $NODE_VERSION (need 18+)"
        TEST_RESULTS+=("node_version:FAIL")
    fi
else
    print_error "Node.js not found"
    TEST_RESULTS+=("node_version:FAIL")
fi

# Test 4: Project Structure
print_info "Test 4: Project Structure"
REQUIRED_FILES=(
    "java-backend-springboot/pom.xml"
    "java-backend-springboot/src/main/java/com/lensoncode/chatgpt/Application.java"
    "java-backend-springboot/src/main/java/com/lensoncode/chatgpt/ChatController.java"
    "alexa-skill-nodejs/package.json"
    "alexa-skill-nodejs/index.js"
    "setup-environment.sh"
    "deploy-simple.sh"
)

MISSING_FILES=()
for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        MISSING_FILES+=("$file")
    fi
done

if [ ${#MISSING_FILES[@]} -eq 0 ]; then
    print_status "All required files present"
    TEST_RESULTS+=("project_structure:PASS")
else
    print_error "Missing files: ${MISSING_FILES[*]}"
    TEST_RESULTS+=("project_structure:FAIL")
fi

# Test 5: Template Files
print_info "Test 5: Template Files"
TEMPLATE_FILES=(
    "environment-variables.template"
    "alexa-skill-nodejs/lambda-env.template"
    "java-backend-springboot/.ebextensions/01-port.config.template"
)

MISSING_TEMPLATES=()
for file in "${TEMPLATE_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        MISSING_TEMPLATES+=("$file")
    fi
done

if [ ${#MISSING_TEMPLATES[@]} -eq 0 ]; then
    print_status "All template files present"
    TEST_RESULTS+=("templates:PASS")
else
    print_error "Missing templates: ${MISSING_TEMPLATES[*]}"
    TEST_RESULTS+=("templates:FAIL")
fi

# Test 6: Java Build Test
print_info "Test 6: Java Build Test"
if [ -f "java-backend-springboot/pom.xml" ]; then
    cd java-backend-springboot
    if mvn clean compile -q > /dev/null 2>&1; then
        print_status "Java backend compiles successfully"
        TEST_RESULTS+=("java_build:PASS")
    else
        print_error "Java backend compilation failed"
        TEST_RESULTS+=("java_build:FAIL")
    fi
    cd ..
else
    print_error "pom.xml not found"
    TEST_RESULTS+=("java_build:FAIL")
fi

# Test 7: Java Test Suite
print_info "Test 7: Java Test Suite"
if [ -f "java-backend-springboot/pom.xml" ]; then
    cd java-backend-springboot
    if mvn test -q > /dev/null 2>&1; then
        print_status "Java tests pass"
        TEST_RESULTS+=("java_tests:PASS")
    else
        print_error "Java tests failed"
        TEST_RESULTS+=("java_tests:FAIL")
    fi
    cd ..
else
    print_error "Cannot run Java tests - pom.xml not found"
    TEST_RESULTS+=("java_tests:FAIL")
fi

# Test 8: Node.js Dependencies
print_info "Test 8: Node.js Dependencies"
if [ -f "alexa-skill-nodejs/package.json" ]; then
    cd alexa-skill-nodejs
    if npm install --silent > /dev/null 2>&1; then
        print_status "Node.js dependencies install successfully"
        TEST_RESULTS+=("node_deps:PASS")
    else
        print_error "Node.js dependency installation failed"
        TEST_RESULTS+=("node_deps:FAIL")
    fi
    cd ..
else
    print_error "package.json not found"
    TEST_RESULTS+=("node_deps:FAIL")
fi

# Test 9: Setup Script Test
print_info "Test 9: Setup Script Validation"
if [ -f "setup-environment.sh" ]; then
    # Test script syntax
    if bash -n setup-environment.sh; then
        print_status "Setup script syntax is valid"
        TEST_RESULTS+=("setup_script:PASS")
    else
        print_error "Setup script has syntax errors"
        TEST_RESULTS+=("setup_script:FAIL")
    fi
else
    print_error "setup-environment.sh not found"
    TEST_RESULTS+=("setup_script:FAIL")
fi

# Test 10: Deploy Script Test
print_info "Test 10: Deploy Script Validation"
if [ -f "deploy-simple.sh" ]; then
    # Test script syntax
    if bash -n deploy-simple.sh; then
        print_status "Deploy script syntax is valid"
        TEST_RESULTS+=("deploy_script:PASS")
    else
        print_error "Deploy script has syntax errors"
        TEST_RESULTS+=("deploy_script:FAIL")
    fi
else
    print_error "deploy-simple.sh not found"
    TEST_RESULTS+=("deploy_script:FAIL")
fi

# Test 11: AWS CLI Configuration
print_info "Test 11: AWS CLI Configuration"
if command -v aws &> /dev/null; then
    if aws sts get-caller-identity > /dev/null 2>&1; then
        print_status "AWS CLI is configured"
        TEST_RESULTS+=("aws_config:PASS")
    else
        print_warning "AWS CLI not configured (run 'aws configure')"
        TEST_RESULTS+=("aws_config:WARN")
    fi
else
    print_error "AWS CLI not installed"
    TEST_RESULTS+=("aws_config:FAIL")
fi

# Test 12: Environment Variables Template Validation
print_info "Test 12: Environment Variables Template Validation"
if [ -f "environment-variables.template" ]; then
    REQUIRED_VARS=("AWS_REGION" "AWS_ACCOUNT_ID" "ALEXA_API_KEY" "BACKEND_HOST")
    MISSING_VARS=()
    
    for var in "${REQUIRED_VARS[@]}"; do
        if ! grep -q "$var" environment-variables.template; then
            MISSING_VARS+=("$var")
        fi
    done
    
    if [ ${#MISSING_VARS[@]} -eq 0 ]; then
        print_status "Environment template has all required variables"
        TEST_RESULTS+=("env_template:PASS")
    else
        print_error "Missing variables in template: ${MISSING_VARS[*]}"
        TEST_RESULTS+=("env_template:FAIL")
    fi
else
    print_error "environment-variables.template not found"
    TEST_RESULTS+=("env_template:FAIL")
fi

# Test 13: Deployment Package Creation
print_info "Test 13: Deployment Package Creation"
if [ -f "java-backend-springboot/pom.xml" ]; then
    cd java-backend-springboot
    if mvn clean package -DskipTests -q > /dev/null 2>&1; then
        if [ -f "target/alexa-chatgpt-backend-1.0.0.jar" ]; then
            print_status "Deployment JAR created successfully"
            TEST_RESULTS+=("deployment_package:PASS")
        else
            print_error "Deployment JAR not found after build"
            TEST_RESULTS+=("deployment_package:FAIL")
        fi
    else
        print_error "Maven package failed"
        TEST_RESULTS+=("deployment_package:FAIL")
    fi
    cd ..
else
    print_error "Cannot create deployment package - pom.xml not found"
    TEST_RESULTS+=("deployment_package:FAIL")
fi

echo
echo "=============================================="
echo "🚀 Deployment Test Results"
echo "=============================================="

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

for result in "${TEST_RESULTS[@]}"; do
    test_name=$(echo "$result" | cut -d':' -f1)
    test_result=$(echo "$result" | cut -d':' -f2)
    
    case "$test_result" in
        "PASS")
            print_status "$test_name"
            PASS_COUNT=$((PASS_COUNT + 1))
            ;;
        "FAIL")
            print_error "$test_name"
            FAIL_COUNT=$((FAIL_COUNT + 1))
            ;;
        "WARN")
            print_warning "$test_name"
            WARN_COUNT=$((WARN_COUNT + 1))
            ;;
    esac
done

echo
echo "Summary:"
echo "  ✅ Passed: $PASS_COUNT"
echo "  ❌ Failed: $FAIL_COUNT"
echo "  ⚠️  Warnings: $WARN_COUNT"

if [ "$FAIL_COUNT" -eq 0 ]; then
    echo
    print_status "All deployment tests passed! Ready to deploy! 🚀"
    exit 0
else
    echo
    print_error "Some deployment tests failed. Please fix the issues above before deploying."
    exit 1
fi
