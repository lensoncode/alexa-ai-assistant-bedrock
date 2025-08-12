# Alexa AI Assistant Setup Guide

This repository contains a complete Alexa skill that integrates with AWS Bedrock (Claude 3 Haiku) via a Spring Boot backend.

## 🏗️ Architecture

```
🗣️ Alexa Device 
    ↓ (voice command)
🔵 Lambda Function (your-region)
    ↓ (HTTP + API key)
🌐 Elastic Beanstalk (your-region)
    ↓ (AWS SDK)
🤖 Bedrock Claude 3 Haiku
    ↓ (AI response)
🗣️ Back to Alexa Device
```

## 🚀 Quick Start

### Prerequisites
- AWS Account with appropriate permissions
- AWS CLI configured
- Java 17+
- Maven 3.6+
- Node.js 18+
- EB CLI

### 1. Install Prerequisites
```bash
./install-prerequisites.sh
```

### 2. Configure Environment Variables
```bash
# Copy template and fill in your values
cp .env.template .env
cp alexa-skill-nodejs/.env.template alexa-skill-nodejs/.env
cp java-backend-springboot/.ebextensions/01-port.config.template java-backend-springboot/.ebextensions/01-port.config

# Edit the files with your specific values
```

### 3. Deploy Backend
```bash
cd java-backend-springboot
eb init
eb create your-environment-name
eb deploy
```

### 4. Deploy Alexa Skill
```bash
cd alexa-skill-nodejs
npm install
zip -r alexa-skill.zip . -x 'node_modules/*' '*.git*'

aws lambda create-function \
  --function-name alexa-chatgpt-skill \
  --runtime nodejs18.x \
  --role arn:aws:iam::YOUR_ACCOUNT_ID:role/lambda-execution-role \
  --handler index.handler \
  --zip-file fileb://alexa-skill.zip \
  --region YOUR_REGION
```

### 5. Set up Alexa Developer Console
1. Go to [Alexa Developer Console](https://developer.amazon.com/alexa/console/ask)
2. Create new skill
3. Use the `skill-package/skill.json` configuration
4. Update the Lambda ARN in the skill configuration

## 🔧 Configuration Files

### Required Configuration
- `.env` - Main environment variables
- `alexa-skill-nodejs/.env` - Lambda environment variables  
- `java-backend-springboot/.ebextensions/01-port.config` - EB environment variables

### Template Files Provided
- `.env.template` - Copy to `.env` and customize
- `alexa-skill-nodejs/.env.template` - Copy to `alexa-skill-nodejs/.env`
- `java-backend-springboot/.ebextensions/01-port.config.template` - Copy and customize

## 💰 Cost Protection

The repository includes automatic cost protection:

1. **CloudWatch Alarms**: $10, $25, $40 thresholds
2. **SNS Notifications**: Email alerts
3. **Automatic Cutoff**: Terminates services at $40 spend

Deploy the budget protection:
```bash
# Update budget-cutoff-lambda.py with your values
# Create Lambda function for automatic cutoff
aws lambda create-function \
  --function-name budget-cutoff-function \
  --runtime python3.9 \
  --role arn:aws:iam::YOUR_ACCOUNT_ID:role/BudgetCutoffRole \
  --handler budget-cutoff-lambda.lambda_handler \
  --zip-file fileb://budget-cutoff-function.zip \
  --region us-east-1
```

## 🔒 Security Features

- API key authentication between Alexa Lambda and backend
- IAM roles with minimal required permissions
- VPC deployment ready (optional)
- Input validation and sanitization

## 📊 Monitoring

- CloudWatch logs for all components
- Health check endpoints
- Performance metrics
- Cost tracking and alerts

## 🧪 Testing

### Test Backend
```bash
curl -X POST http://YOUR_EB_URL/chat \
  -H 'Content-Type: application/json' \
  -H 'x-api-key: YOUR_API_KEY' \
  -d '{"message": "Hello, what is AI?"}'
```

### Test Alexa Skill
"Alexa, ask my ai what is artificial intelligence?"

## 📚 Documentation

- `README.md` - This file
- `SECURITY.md` - Security considerations
- `COST_OPTIMIZATION.md` - Cost optimization strategies
- `TESTING_GUIDE.md` - Comprehensive testing guide
- `AWS_USER_PERMISSIONS.md` - Required AWS permissions

## 🆘 Troubleshooting

### Common Issues
| Issue | Solution |
|-------|----------|
| EB CLI not found | `brew install aws-elasticbeanstalk` |
| Bedrock access denied | Request access in AWS Console |
| Lambda timeout | Increase timeout in Lambda configuration |
| API key errors | Check environment variable configuration |

### Useful Commands
```bash
# Check EB status
eb status

# View logs
eb logs

# Check Lambda
aws lambda get-function --function-name alexa-chatgpt-skill

# Test connectivity
curl -I http://YOUR_EB_URL/actuator/health
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## ⚠️ Important Notes

- Never commit sensitive information (API keys, account IDs, emails)
- Always use environment variables for configuration
- Test in a development environment first
- Monitor costs regularly
- Keep dependencies updated

## 🎯 Next Steps After Setup

1. **Request Bedrock Access**: Enable Claude 3 Haiku in your AWS region
2. **Test Integration**: Verify end-to-end functionality
3. **Set Up Monitoring**: Configure additional CloudWatch metrics
4. **Optimize Costs**: Review and adjust resource allocation
5. **Scale**: Consider auto-scaling for production use
