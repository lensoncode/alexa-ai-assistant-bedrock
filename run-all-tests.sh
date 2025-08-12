#!/bin/bash

# Comprehensive Test Runner for Alexa AI Assistant
# Runs all tests: unit, integration, and deployment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BOLD}${BLUE}$1${NC}"
    echo "$(printf '=%.0s' {1..50})"
}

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

# Configuration
SKIP_INTEGRATION=${SKIP_INTEGRATION:-false}
SKIP_DEPLOYMENT=${SKIP_DEPLOYMENT:-false}
VERBOSE=${VERBOSE:-false}

echo -e "${BOLD}🧪 Alexa AI Assistant - Comprehensive Test Suite${NC}"
echo "=================================================="
echo

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-integration)
            SKIP_INTEGRATION=true
            shift
            ;;
        --skip-deployment)
            SKIP_DEPLOYMENT=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [options]"
            echo "Options:"
            echo "  --skip-integration  Skip integration tests"
            echo "  --skip-deployment   Skip deployment tests"
            echo "  --verbose          Enable verbose output"
            echo "  --help, -h         Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Test results tracking
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
WARNINGS=0

# Function to run a test suite
run_test_suite() {
    local suite_name="$1"
    local command="$2"
    local required="$3"
    
    print_header "$suite_name"
    
    if $VERBOSE; then
        echo "Running: $command"
        echo
    fi
    
    if eval "$command"; then
        print_status "$suite_name completed successfully"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo
        return 0
    else
        if [ "$required" = "true" ]; then
            print_error "$suite_name failed"
            FAILED_TESTS=$((FAILED_TESTS + 1))
            echo
            return 1
        else
            print_warning "$suite_name failed (non-critical)"
            WARNINGS=$((WARNINGS + 1))
            echo
            return 0
        fi
    fi
}

# 1. Java Unit Tests
TOTAL_TESTS=$((TOTAL_TESTS + 1))
run_test_suite "Java Unit Tests" "cd java-backend-springboot && mvn test" true

# 2. Node.js Tests (if available)
if [ -f "alexa-skill-nodejs/package.json" ] && grep -q '"test"' alexa-skill-nodejs/package.json; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    run_test_suite "Node.js Lambda Tests" "cd alexa-skill-nodejs && npm test" true
else
    print_info "Skipping Node.js tests (not configured)"
fi

# 3. Integration Tests
if [ "$SKIP_INTEGRATION" = "false" ]; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    run_test_suite "Integration Tests" "./test-integration.sh" false
else
    print_info "Skipping integration tests (--skip-integration specified)"
fi

# 4. Deployment Tests
if [ "$SKIP_DEPLOYMENT" = "false" ]; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    run_test_suite "Deployment Tests" "./test-deployment.sh" true
else
    print_info "Skipping deployment tests (--skip-deployment specified)"
fi

# 5. Security Checks
TOTAL_TESTS=$((TOTAL_TESTS + 1))
print_header "Security Checks"

SECURITY_ISSUES=0

# Check for hardcoded secrets
if grep -r "aws_access_key\|aws_secret_key\|password\|secret" --include="*.java" --include="*.js" --include="*.json" --exclude-dir=node_modules --exclude-dir=target . > /dev/null 2>&1; then
    print_error "Potential hardcoded secrets found"
    SECURITY_ISSUES=$((SECURITY_ISSUES + 1))
fi

# Check for TODO/FIXME comments that might indicate security issues
if grep -r "TODO.*security\|FIXME.*security\|TODO.*auth\|FIXME.*auth" --include="*.java" --include="*.js" . > /dev/null 2>&1; then
    print_warning "Security-related TODO/FIXME comments found"
    WARNINGS=$((WARNINGS + 1))
fi

# Check for .env files in git (should be ignored)
if git ls-files | grep "\.env$" > /dev/null 2>&1; then
    print_error ".env files are tracked by git (security risk)"
    SECURITY_ISSUES=$((SECURITY_ISSUES + 1))
fi

if [ $SECURITY_ISSUES -eq 0 ]; then
    print_status "Security checks passed"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    print_error "Security checks failed"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

echo

# 6. Code Quality Checks
TOTAL_TESTS=$((TOTAL_TESTS + 1))
print_header "Code Quality Checks"

QUALITY_ISSUES=0

# Check for large files that shouldn't be in repo
if find . -size +10M -not -path "./node_modules/*" -not -path "./target/*" -not -path "./.git/*" | grep -q .; then
    print_warning "Large files found in repository"
    WARNINGS=$((WARNINGS + 1))
fi

# Check for proper .gitignore
if [ ! -f ".gitignore" ]; then
    print_error ".gitignore file missing"
    QUALITY_ISSUES=$((QUALITY_ISSUES + 1))
elif ! grep -q "node_modules" .gitignore || ! grep -q "target/" .gitignore || ! grep -q ".env" .gitignore; then
    print_error ".gitignore is incomplete"
    QUALITY_ISSUES=$((QUALITY_ISSUES + 1))
fi

# Check for README
if [ ! -f "README.md" ]; then
    print_warning "README.md file missing"
    WARNINGS=$((WARNINGS + 1))
fi

if [ $QUALITY_ISSUES -eq 0 ]; then
    print_status "Code quality checks passed"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    print_error "Code quality checks failed"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

echo

# Final Results
print_header "Test Summary"

echo "Total test suites: $TOTAL_TESTS"
echo -e "✅ Passed: ${GREEN}$PASSED_TESTS${NC}"
echo -e "❌ Failed: ${RED}$FAILED_TESTS${NC}"
echo -e "⚠️  Warnings: ${YELLOW}$WARNINGS${NC}"

echo

if [ $FAILED_TESTS -eq 0 ]; then
    print_status "🎉 All critical tests passed!"
    echo
    echo "Your project is ready for:"
    echo "  • Development"
    echo "  • Testing"
    echo "  • Deployment"
    echo
    exit 0
else
    print_error "❌ Some critical tests failed!"
    echo
    echo "Please fix the following issues:"
    echo "  • Review failed test output above"
    echo "  • Fix any critical errors"
    echo "  • Re-run tests before deployment"
    echo
    exit 1
fi
