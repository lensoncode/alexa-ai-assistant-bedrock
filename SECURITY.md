# Security Configuration

## Overview
This document outlines the security measures implemented to protect your Alexa ChatGPT backend service.

## Current Security Implementation

### 1. API Key Authentication
- **Purpose**: Restrict access to only authorized Alexa skill requests
- **Implementation**: Simple API key validation via HTTP header `x-api-key`
- **Configuration**: Set via environment variable `ALEXA_API_KEY`

### 2. Security Headers
The backend validates the `x-api-key` header against the configured API key:
```java
@RequestHeader(value = "x-api-key", required = false) String apiKey
```

### 3. Environment Configuration
```properties
# In application.properties
alexa.api.key=${ALEXA_API_KEY:}

# In Elastic Beanstalk
ALEXA_API_KEY: your-secure-api-key-here
```

## Security Considerations

### ✅ What's Protected
- **API Key Required**: All `/chat` requests must include valid API key
- **Unauthorized Requests Blocked**: Returns 401 for invalid/missing keys
- **Logging**: Failed authentication attempts are logged

### ⚠️ Current Limitations
- **No Rate Limiting**: Unlimited requests per API key
- **No IP Whitelisting**: Any IP can access with valid key
- **No Request Signing**: Simple header-based auth
- **Public Endpoint**: Service is accessible from internet

### 🔒 Recommended Additional Security

#### Option 1: Enhanced API Security
```java
// Add rate limiting
@RateLimit(requests = 100, window = "1m")

// Add IP whitelisting
@AllowedIPs({"10.0.0.0/8", "172.16.0.0/12"})

// Add request signing
@SignedRequest(secret = "${SIGNING_SECRET}")
```

#### Option 2: AWS WAF Integration
- Web Application Firewall rules
- Rate limiting at ALB level
- IP reputation filtering
- Geographic restrictions

#### Option 3: Private Network
- VPC-only access
- No public internet exposure
- VPN/PrivateLink for Alexa communication

## Production Security Checklist

### Before Deployment
- [ ] Generate strong API key (32+ characters, random)
- [ ] Set `ALEXA_API_KEY` environment variable
- [ ] Configure AWS WAF if needed
- [ ] Set up CloudWatch alarms for auth failures
- [ ] Review security group rules

### Monitoring
- [ ] Monitor authentication failures
- [ ] Track API usage patterns
- [ ] Set up alerts for unusual traffic
- [ ] Review CloudWatch logs regularly

### Cost Protection
- [ ] Set Bedrock usage limits
- [ ] Configure billing alerts
- [ ] Monitor API call volumes
- [ ] Set up auto-scaling limits

## API Key Management

### Generating Secure Keys
```bash
# Generate a secure API key
openssl rand -base64 32

# Or use UUID
uuidgen | tr -d '-'
```

### Rotating Keys
1. Generate new API key
2. Update Lambda environment variable
3. Update EB environment variable
4. Deploy both services
5. Monitor for any failures

### Key Storage
- **Never** commit API keys to git
- Use AWS Systems Manager Parameter Store
- Use AWS Secrets Manager for sensitive data
- Rotate keys regularly

## Testing Security

### Valid Request
```bash
curl -X POST https://your-eb-url/chat \
  -H "Content-Type: application/json" \
  -H "x-api-key: your-secure-api-key" \
  -d '{"message": "Hello"}'
```

### Invalid Request (Should Fail)
```bash
curl -X POST https://your-eb-url/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello"}'
# Should return 401 Unauthorized
```

## Emergency Response

### If API Key is Compromised
1. Immediately rotate the API key
2. Update both Lambda and EB environments
3. Deploy updated services
4. Monitor for unauthorized usage
5. Review logs for breach indicators

### If Service is Under Attack
1. Enable AWS WAF rules
2. Block suspicious IP addresses
3. Implement rate limiting
4. Consider temporary service shutdown
5. Contact AWS support if needed

## Compliance Notes

### GDPR Considerations
- Log only necessary data
- Implement data retention policies
- Provide data deletion capabilities
- Document data processing activities

### SOC 2 Considerations
- Implement access controls
- Enable audit logging
- Regular security assessments
- Incident response procedures

## Next Steps

1. **Immediate**: Deploy with API key authentication
2. **Short-term**: Add rate limiting and monitoring
3. **Medium-term**: Consider AWS WAF integration
4. **Long-term**: Evaluate private network deployment

## Resources

- [AWS WAF Documentation](https://docs.aws.amazon.com/waf/)
- [Spring Security Documentation](https://spring.io/projects/spring-security)
- [AWS Security Best Practices](https://aws.amazon.com/security/security-learning/)
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)
