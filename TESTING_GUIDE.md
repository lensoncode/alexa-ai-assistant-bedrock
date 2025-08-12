# Testing Guide for Alexa AI Assistant

This guide covers all testing aspects of the Alexa AI Assistant project, from unit tests to deployment validation.

## 🧪 Test Structure

### Test Types

1. **Unit Tests** - Test individual components in isolation
2. **Integration Tests** - Test component interactions and API endpoints
3. **Deployment Tests** - Validate deployment readiness and configuration
4. **Security Tests** - Check for security vulnerabilities
5. **End-to-End Tests** - Test complete user workflows

### Test Organization

```
alexa-chatgpt-java/
├── java-backend-springboot/
│   └── src/test/java/           # Java unit tests
├── alexa-skill-nodejs/
│   └── test/                    # Node.js Lambda tests
├── test-integration.sh          # Integration test suite
├── test-deployment.sh           # Deployment validation
├── run-all-tests.sh            # Comprehensive test runner
└── .github/workflows/ci.yml    # CI/CD pipeline
```

## 🚀 Running Tests

### Quick Start

```bash
# Run all tests
./run-all-tests.sh

# Run only critical tests (skip integration)
./run-all-tests.sh --skip-integration

# Run with verbose output
./run-all-tests.sh --verbose
```

### Individual Test Suites

#### Java Unit Tests
```bash
cd java-backend-springboot
mvn test
```

#### Node.js Lambda Tests
```bash
cd alexa-skill-nodejs
npm test
```

#### Integration Tests
```bash
# Requires running backend
./test-integration.sh
```

#### Deployment Tests
```bash
./test-deployment.sh
```

## 📋 Test Coverage

### Java Backend Tests (`ChatControllerTest.java`)

- ✅ Health endpoint functionality
- ✅ Chat endpoint with valid requests
- ✅ API key authentication (valid/invalid/missing)
- ✅ Input validation (empty messages, invalid JSON)
- ✅ Error handling (Bedrock failures)
- ✅ MCP token handling
- ✅ Response format validation

### Java Backend Tests (`ApplicationTest.java`)

- ✅ Spring context loading
- ✅ Bean configuration (BedrockClient, ObjectMapper)
- ✅ Environment variable injection

### Node.js Lambda Tests (`index.test.js`)

- ✅ Environment variable loading
- ✅ HTTP/HTTPS protocol selection
- ✅ Request handling (valid/empty questions)
- ✅ Error handling (network errors, timeouts)
- ✅ Configuration validation

### Integration Tests (`test-integration.sh`)

- ✅ Backend health check
- ✅ API endpoint security
- ✅ Input validation
- ✅ Response format validation
- ✅ CORS headers
- ✅ Response time monitoring
- ✅ Environment configuration

### Deployment Tests (`test-deployment.sh`)

- ✅ Prerequisites validation (Java, Node.js, AWS CLI)
- ✅ Version compatibility
- ✅ Project structure validation
- ✅ Template file presence
- ✅ Build process validation
- ✅ Script syntax validation
- ✅ AWS CLI configuration
- ✅ Environment variable templates

## 🔧 Test Configuration

### Environment Variables for Testing

```bash
# Integration tests
export BACKEND_URL="http://localhost:5000"
export ALEXA_API_KEY="test-key-for-integration"

# Skip certain test suites
export SKIP_INTEGRATION=true
export SKIP_DEPLOYMENT=false

# Verbose output
export VERBOSE=true
```

### Test Data

#### Valid Test Requests
```json
{
  "message": "What is artificial intelligence?"
}
```

#### Invalid Test Requests
```json
{
  "message": ""
}
```

### Mock Responses
```json
{
  "response": "AI is artificial intelligence.",
  "model": "claude-3-haiku-20240307-v1:0",
  "timestamp": 1640995200000
}
```

## 🚨 Continuous Integration

### GitHub Actions Pipeline

The CI/CD pipeline runs automatically on:
- **Push to main**: Full test suite + production deployment
- **Push to develop**: Full test suite + staging deployment  
- **Pull requests**: Test suite only

### Pipeline Stages

1. **Test** - Unit and integration tests
2. **Security Scan** - Vulnerability and secret detection
3. **Code Quality** - Code standards and structure validation
4. **Integration Test** - End-to-end functionality (main branch only)
5. **Deploy** - Automated deployment (if tests pass)

### Required Secrets (GitHub)

```bash
AWS_ACCESS_KEY_ID     # AWS access key for deployment
AWS_SECRET_ACCESS_KEY # AWS secret key for deployment
AWS_REGION           # AWS region (e.g., eu-central-1)
```

## 🔍 Test Best Practices

### Writing Tests

1. **Descriptive Names**: Use clear, descriptive test method names
2. **Arrange-Act-Assert**: Structure tests with clear setup, execution, and validation
3. **Mock External Dependencies**: Use mocks for AWS services, HTTP calls
4. **Test Edge Cases**: Include error conditions, empty inputs, invalid data
5. **Independent Tests**: Each test should be runnable in isolation

### Example Test Structure

```java
@Test
void chatEndpoint_WithValidRequest_ShouldReturnResponse() {
    // Arrange
    String validRequest = "{\"message\": \"Hello\"}";
    mockBedrockResponse();
    
    // Act & Assert
    mockMvc.perform(post("/chat")
            .contentType(MediaType.APPLICATION_JSON)
            .header("x-api-key", testApiKey)
            .content(validRequest))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.response").exists())
        .andExpect(jsonPath("$.model").value("claude-3-haiku"));
}
```

### Test Data Management

- Use consistent test data across test suites
- Keep test data minimal but representative
- Use builders or factories for complex test objects
- Clean up test data after tests complete

## 📊 Test Reporting

### Maven Surefire Reports
```bash
# Generated after running Java tests
java-backend-springboot/target/surefire-reports/
```

### Test Coverage
```bash
# Add to pom.xml for coverage reports
mvn jacoco:report
```

### CI/CD Reports

- Test results are uploaded as artifacts in GitHub Actions
- Failed tests block deployment
- Security scan results are reported in pipeline

## 🐛 Troubleshooting Tests

### Common Issues

#### Java Tests Fail
```bash
# Check Java version
java -version

# Clean and rebuild
cd java-backend-springboot
mvn clean compile test
```

#### Integration Tests Fail
```bash
# Check backend is running
curl http://localhost:5000/health

# Check environment variables
echo $BACKEND_URL
echo $ALEXA_API_KEY
```

#### Node.js Tests Fail
```bash
# Check Node.js version
node --version

# Reinstall dependencies
cd alexa-skill-nodejs
rm -rf node_modules package-lock.json
npm install
```

### Debug Mode

```bash
# Run tests with debug output
./run-all-tests.sh --verbose

# Java tests with debug
cd java-backend-springboot
mvn test -X

# Node.js tests with debug
cd alexa-skill-nodejs
DEBUG=* npm test
```

## 📈 Test Metrics

### Success Criteria

- **Unit Tests**: 100% pass rate
- **Integration Tests**: 90%+ pass rate (some may be environment-dependent)
- **Security Tests**: 100% pass rate (no vulnerabilities)
- **Deployment Tests**: 100% pass rate

### Performance Benchmarks

- **Health Endpoint**: < 100ms response time
- **Chat Endpoint**: < 5s response time (including Bedrock call)
- **Build Time**: < 2 minutes for full build
- **Test Suite**: < 5 minutes for complete test run

## 🔄 Test Maintenance

### Regular Tasks

1. **Update Dependencies**: Keep test frameworks current
2. **Review Test Coverage**: Ensure new code is tested
3. **Update Test Data**: Keep test scenarios relevant
4. **Monitor CI Pipeline**: Address any infrastructure issues
5. **Security Updates**: Update security scanning tools

### Adding New Tests

1. Follow existing test patterns
2. Add tests for new features
3. Update integration tests for API changes
4. Document new test scenarios
5. Update CI pipeline if needed

---

## 🎯 Quick Reference

### Test Commands
```bash
./run-all-tests.sh                    # All tests
./run-all-tests.sh --skip-integration # Skip integration tests
mvn test                              # Java unit tests only
npm test                              # Node.js tests only
./test-integration.sh                 # Integration tests only
./test-deployment.sh                  # Deployment validation only
```

### Test Status Codes
- ✅ **PASS** - Test successful
- ❌ **FAIL** - Test failed (blocks deployment)
- ⚠️ **WARN** - Test warning (doesn't block deployment)
- ➖ **SKIP** - Test skipped

This comprehensive testing strategy ensures your Alexa AI Assistant is reliable, secure, and ready for production deployment! 🚀