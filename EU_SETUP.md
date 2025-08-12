# EU Central Region Setup Guide

This guide is specifically for setting up the Alexa ChatGPT integration in the EU Central (Frankfurt) region.

## Quick Setup for EU Central

### 1. AWS Bedrock Setup (EU Central)

1. **Enable Bedrock Access in EU Central**:
   - Go to AWS Bedrock console in `eu-central-1` region
   - Request access to Claude 3 Haiku model
   - Wait for approval (usually takes 24-48 hours)

2. **Configure IAM Permissions**:
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "bedrock:InvokeModel"
         ],
                   "Resource": "arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0"
       }
     ]
   }
   ```

### 2. Environment Variables

Set these environment variables for EU Central:

```bash
export AWS_REGION=eu-central-1
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
```

### 3. Quick Deployment

```bash
# Build and deploy everything
./deploy.sh

# Test the deployment
./test.sh
```

### 4. Alexa Skill Configuration

When deploying the Alexa skill, make sure to:

1. **Update the Lambda ARN** in `alexa-skill-nodejs/skill-package/skill.json`:
   ```json
   "uri": "arn:aws:lambda:eu-central-1:YOUR_ACCOUNT_ID:function:alexa-chatgpt-skill"
   ```

2. **Deploy Lambda in EU Central**:
   ```bash
   cd alexa-skill-nodejs
   ask deploy --target lambda
   ```

### 5. Testing

Test your setup:

```bash
# Test backend
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello from EU Central!"}'

# Test Alexa skill
# Say: "Alexa, ask AI Assistant what is the weather in Frankfurt?"
```

### 6. Production Deployment

For production in EU Central:

1. **Deploy Backend to ECS/Fargate** in `eu-central-1`
2. **Deploy Lambda** in `eu-central-1`
3. **Configure Application Load Balancer** in `eu-central-1`
4. **Update Alexa skill endpoint** to point to your production backend

### 7. Monitoring

Monitor your EU Central deployment:

- **CloudWatch Logs**: Check Lambda and ECS logs
- **CloudTrail**: Monitor Bedrock API calls
- **X-Ray**: Trace requests through the system

### 8. Cost Optimization

EU Central pricing considerations:

- **Bedrock**: Check EU Central pricing for Claude models
- **Lambda**: EU Central Lambda pricing
- **ECS**: EU Central ECS pricing
- **Data Transfer**: Consider data transfer costs between services

### 9. Compliance

EU Central considerations:

- **GDPR**: Ensure data processing compliance
- **Data Residency**: Verify data stays in EU
- **Privacy**: Review privacy policies for EU users

## Troubleshooting EU Central Issues

### Common EU Central Issues

1. **Bedrock Model Not Available**:
   - Verify model is available in `eu-central-1`
   - Check model access permissions

2. **Lambda Cold Start**:
   - Consider using provisioned concurrency
   - Optimize Lambda function size

3. **Network Latency**:
   - Deploy all components in same region
   - Use VPC endpoints for AWS services

### Support

For EU Central specific issues:
- Check AWS EU Central documentation
- Contact AWS EU support
- Review EU compliance requirements
