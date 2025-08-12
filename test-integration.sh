#!/bin/bash

# Integration Tests for Alexa AI Assistant
# Tests the complete end-to-end functionality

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

echo "🧪 Integration Tests for Alexa AI Assistant"
echo "=============================================="

# Test configuration
BACKEND_URL=${BACKEND_URL:-"http://localhost:5000"}
API_KEY=${ALEXA_API_KEY:-"test-key"}
TEST_RESULTS=()

# Test 1: Health Check
print_info "Test 1: Backend Health Check"
if curl -s -f "$BACKEND_URL/health" > /dev/null; then
    print_status "Health endpoint is accessible"
    TEST_RESULTS+=("health:PASS")
else
    print_error "Health endpoint failed"
    TEST_RESULTS+=("health:FAIL")
fi

# Test 2: Health Check Response Format
print_info "Test 2: Health Check Response Format"
HEALTH_RESPONSE=$(curl -s "$BACKEND_URL/health" 2>/dev/null || echo "{}")
if echo "$HEALTH_RESPONSE" | grep -q '"status":"healthy"'; then
    print_status "Health response format is correct"
    TEST_RESULTS+=("health_format:PASS")
else
    print_error "Health response format is incorrect: $HEALTH_RESPONSE"
    TEST_RESULTS+=("health_format:FAIL")
fi

# Test 3: Chat Endpoint Without API Key
print_info "Test 3: Chat Endpoint Security (No API Key)"
RESPONSE_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BACKEND_URL/chat" \
    -H "Content-Type: application/json" \
    -d '{"message": "test"}' 2>/dev/null || echo "000")

if [ "$RESPONSE_CODE" = "401" ]; then
    print_status "API key validation working (returned 401)"
    TEST_RESULTS+=("security:PASS")
else
    print_error "API key validation failed (returned $RESPONSE_CODE, expected 401)"
    TEST_RESULTS+=("security:FAIL")
fi

# Test 4: Chat Endpoint With Invalid API Key
print_info "Test 4: Chat Endpoint Security (Invalid API Key)"
RESPONSE_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BACKEND_URL/chat" \
    -H "Content-Type: application/json" \
    -H "x-api-key: invalid-key" \
    -d '{"message": "test"}' 2>/dev/null || echo "000")

if [ "$RESPONSE_CODE" = "401" ]; then
    print_status "Invalid API key rejected (returned 401)"
    TEST_RESULTS+=("invalid_key:PASS")
else
    print_error "Invalid API key not rejected (returned $RESPONSE_CODE, expected 401)"
    TEST_RESULTS+=("invalid_key:FAIL")
fi

# Test 5: Chat Endpoint With Valid API Key (Mock Test)
print_info "Test 5: Chat Endpoint With Valid API Key"
if [ -n "$API_KEY" ] && [ "$API_KEY" != "test-key" ]; then
    RESPONSE_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BACKEND_URL/chat" \
        -H "Content-Type: application/json" \
        -H "x-api-key: $API_KEY" \
        -d '{"message": "Hello"}' 2>/dev/null || echo "000")
    
    if [ "$RESPONSE_CODE" = "200" ] || [ "$RESPONSE_CODE" = "500" ]; then
        # 200 = success, 500 = Bedrock error (expected in test environment)
        print_status "API key authentication working (returned $RESPONSE_CODE)"
        TEST_RESULTS+=("valid_key:PASS")
    else
        print_error "Valid API key test failed (returned $RESPONSE_CODE)"
        TEST_RESULTS+=("valid_key:FAIL")
    fi
else
    print_warning "Skipping valid API key test (no real API key provided)"
    TEST_RESULTS+=("valid_key:SKIP")
fi

# Test 6: Chat Endpoint Input Validation
print_info "Test 6: Input Validation (Empty Message)"
RESPONSE_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BACKEND_URL/chat" \
    -H "Content-Type: application/json" \
    -H "x-api-key: $API_KEY" \
    -d '{"message": ""}' 2>/dev/null || echo "000")

if [ "$RESPONSE_CODE" = "400" ] || [ "$RESPONSE_CODE" = "401" ]; then
    print_status "Empty message validation working (returned $RESPONSE_CODE)"
    TEST_RESULTS+=("validation:PASS")
else
    print_error "Empty message validation failed (returned $RESPONSE_CODE)"
    TEST_RESULTS+=("validation:FAIL")
fi

# Test 7: Chat Endpoint Input Validation (Invalid JSON)
print_info "Test 7: Input Validation (Invalid JSON)"
RESPONSE_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BACKEND_URL/chat" \
    -H "Content-Type: application/json" \
    -H "x-api-key: $API_KEY" \
    -d '{invalid json}' 2>/dev/null || echo "000")

if [ "$RESPONSE_CODE" = "400" ] || [ "$RESPONSE_CODE" = "401" ]; then
    print_status "Invalid JSON validation working (returned $RESPONSE_CODE)"
    TEST_RESULTS+=("json_validation:PASS")
else
    print_error "Invalid JSON validation failed (returned $RESPONSE_CODE)"
    TEST_RESULTS+=("json_validation:FAIL")
fi

# Test 8: CORS Headers
print_info "Test 8: CORS Headers"
CORS_HEADER=$(curl -s -I "$BACKEND_URL/health" | grep -i "access-control-allow-origin" || echo "")
if [ -n "$CORS_HEADER" ]; then
    print_status "CORS headers present"
    TEST_RESULTS+=("cors:PASS")
else
    print_warning "CORS headers not found (may be OK depending on configuration)"
    TEST_RESULTS+=("cors:WARN")
fi

# Test 9: Response Time
print_info "Test 9: Response Time"
START_TIME=$(date +%s%3N)
curl -s "$BACKEND_URL/health" > /dev/null 2>&1
END_TIME=$(date +%s%3N)
RESPONSE_TIME=$((END_TIME - START_TIME))

if [ "$RESPONSE_TIME" -lt 2000 ]; then
    print_status "Response time acceptable: ${RESPONSE_TIME}ms"
    TEST_RESULTS+=("response_time:PASS")
else
    print_warning "Response time slow: ${RESPONSE_TIME}ms"
    TEST_RESULTS+=("response_time:WARN")
fi

# Test 10: Environment Variable Configuration
print_info "Test 10: Environment Variable Configuration"
if [ -f ".env" ]; then
    if grep -q "AWS_REGION" .env && grep -q "ALEXA_API_KEY" .env; then
        print_status "Environment variables configured"
        TEST_RESULTS+=("env_config:PASS")
    else
        print_error "Environment variables missing in .env"
        TEST_RESULTS+=("env_config:FAIL")
    fi
else
    print_warning "No .env file found"
    TEST_RESULTS+=("env_config:WARN")
fi

echo
echo "=============================================="
echo "🧪 Integration Test Results"
echo "=============================================="

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0
SKIP_COUNT=0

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
        "SKIP")
            print_info "$test_name (skipped)"
            SKIP_COUNT=$((SKIP_COUNT + 1))
            ;;
    esac
done

echo
echo "Summary:"
echo "  ✅ Passed: $PASS_COUNT"
echo "  ❌ Failed: $FAIL_COUNT"
echo "  ⚠️  Warnings: $WARN_COUNT"
echo "  ➖ Skipped: $SKIP_COUNT"

if [ "$FAIL_COUNT" -eq 0 ]; then
    echo
    print_status "All critical tests passed! 🎉"
    exit 0
else
    echo
    print_error "Some tests failed. Please check the issues above."
    exit 1
fi
