#!/bin/bash

# Prerequisites Installation Script for Alexa ChatGPT Integration
set -e

echo "🔧 Installing prerequisites for Alexa ChatGPT deployment..."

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

# Check if Homebrew is installed
check_homebrew() {
    if ! command -v brew &> /dev/null; then
        print_error "Homebrew is not installed. Please install it first:"
        echo "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
        exit 1
    fi
    print_status "Homebrew is installed"
}

# Install Java
install_java() {
    print_step "Installing Java..."
    
    if ! command -v java &> /dev/null; then
        print_status "Installing OpenJDK 17..."
        brew install openjdk@17
        
        # Create symlink
        sudo ln -sfn /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-17.jdk
        
        print_status "Java installed successfully"
    else
        print_status "Java is already installed: $(java -version 2>&1 | head -n 1)"
    fi
}

# Install Maven
install_maven() {
    print_step "Installing Maven..."
    
    if ! command -v mvn &> /dev/null; then
        print_status "Installing Maven..."
        brew install maven
        print_status "Maven installed successfully"
    else
        print_status "Maven is already installed: $(mvn -version | head -n 1)"
    fi
}

# Install Node.js
install_nodejs() {
    print_step "Installing Node.js..."
    
    if ! command -v node &> /dev/null; then
        print_status "Installing Node.js..."
        brew install node
        print_status "Node.js installed successfully"
    else
        print_status "Node.js is already installed: $(node --version)"
    fi
}

# Install AWS CLI
install_aws_cli() {
    print_step "Installing AWS CLI..."
    
    if ! command -v aws &> /dev/null; then
        print_status "Installing AWS CLI..."
        brew install awscli
        print_status "AWS CLI installed successfully"
    else
        print_status "AWS CLI is already installed: $(aws --version)"
    fi
}

# Install EB CLI
install_eb_cli() {
    print_step "Installing EB CLI..."
    
    if ! command -v eb &> /dev/null; then
        print_status "Installing EB CLI..."
        brew install aws-elasticbeanstalk
        print_status "EB CLI installed successfully"
    else
        print_status "EB CLI is already installed: $(eb --version)"
    fi
}

# Install ASK CLI (optional)
install_ask_cli() {
    print_step "Installing ASK CLI (optional)..."
    
    if ! command -v ask &> /dev/null; then
        print_status "Installing ASK CLI..."
        npm install -g ask-cli
        print_status "ASK CLI installed successfully"
    else
        print_status "ASK CLI is already installed: $(ask --version)"
    fi
}

# Verify installations
verify_installations() {
    print_step "Verifying installations..."
    
    echo
    echo "📋 Installation Summary:"
    echo "========================"
    
    # Check Java
    if command -v java &> /dev/null; then
        echo "✅ Java: $(java -version 2>&1 | head -n 1)"
    else
        echo "❌ Java: Not installed"
    fi
    
    # Check Maven
    if command -v mvn &> /dev/null; then
        echo "✅ Maven: $(mvn -version | head -n 1)"
    else
        echo "❌ Maven: Not installed"
    fi
    
    # Check Node.js
    if command -v node &> /dev/null; then
        echo "✅ Node.js: $(node --version)"
    else
        echo "❌ Node.js: Not installed"
    fi
    
    # Check AWS CLI
    if command -v aws &> /dev/null; then
        echo "✅ AWS CLI: $(aws --version)"
    else
        echo "❌ AWS CLI: Not installed"
    fi
    
    # Check EB CLI
    if command -v eb &> /dev/null; then
        echo "✅ EB CLI: $(eb --version)"
    else
        echo "❌ EB CLI: Not installed"
    fi
    
    # Check ASK CLI
    if command -v ask &> /dev/null; then
        echo "✅ ASK CLI: $(ask --version)"
    else
        echo "❌ ASK CLI: Not installed"
    fi
    
    echo "========================"
}

# Main function
main() {
    echo "Prerequisites Installation for Alexa ChatGPT Integration"
    echo "========================================================"
    echo
    
    check_homebrew
    install_java
    install_maven
    install_nodejs
    install_aws_cli
    install_eb_cli
    install_ask_cli
    verify_installations
    
    echo
    print_status "🎉 Prerequisites installation completed!"
    echo
    echo "📝 Next steps:"
    echo "1. Configure AWS credentials: aws configure"
    echo "2. Test the setup: ./test-local.sh"
    echo "3. Deploy the application: ./deploy-eb.sh"
    echo
    echo "💡 Optional:"
    echo "- Login to Alexa Developer Console: ask init"
    echo "- Use enhanced deployment: ./deploy-complete.sh"
}

# Run main function
main "$@"
