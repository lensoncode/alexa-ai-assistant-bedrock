# Production Configuration Summary

## 🚀 **Quick Setup Checklist**

### **1. AWS Setup**
```bash
# Configure AWS CLI
aws configure
# Enter: Access Key, Secret Key, Region: eu-central-1, Format: json

# Verify Bedrock access
aws bedrock list-foundation-models --region eu-central-1
```

### **2. Backend Environment Variables**
```bash
# Required for Elastic Beanstalk
AWS_REGION=eu-central-1
SERVER_PORT=8080
JAVA_HOME=/usr/lib/jvm/java-17-amazon-corretto
AWS_BEDROCK_MODEL_ID=anthropic.claude-3-haiku-20240307-v1:0
```

### **3. Alexa Skill Environment Variables**
```bash
# Required for Lambda
BACKEND_HOST=your-eb-environment.elasticbeanstalk.com
BACKEND_PORT=80
BACKEND_PROTOCOL=https
```

## 🔧 **Key Configuration Files**

### **Backend (Spring Boot)**
- `java-backend-springboot/.ebextensions/01-environment.config` - EB environment settings
- `java-backend-springboot/.ebextensions/02-security.config` - Security groups
- `java-backend-springboot/.ebextensions/03-bedrock-permissions.config` - IAM policies
- `java-backend-springboot/src/main/resources/application.properties` - App config

### **Alexa Skill**
- `alexa-skill-nodejs/index.js` - Lambda function
- `alexa-skill-nodejs/skill-package/skill.json` - Skill manifest
- `alexa-skill-nodejs/skill-package/interactionModels/custom/en-US.json` - Interaction model

## 📋 **Deployment Commands**

### **Full Deployment**
```bash
# Deploy everything
./deploy-eb.sh
```

### **Manual Deployment**
```bash
# Backend only
cd java-backend-springboot
eb deploy

# Lambda only
cd alexa-skill-nodejs
zip -r function.zip .
aws lambda update-function-code --function-name alexa-chatgpt-skill --zip-file fileb://function.zip
```

## 🔐 **Security Requirements**

### **IAM Permissions Needed**
- **EC2 Role**: `bedrock:InvokeModel` on Claude 3 Haiku
- **Lambda Role**: Basic execution role
- **User Role**: EB, Lambda, IAM management

### **Security Groups**
- **Backend**: Ports 80, 443, 8080 open
- **Lambda**: No inbound rules needed

## 📊 **Monitoring**

### **Health Checks**
```bash
# Backend health
curl https://your-eb-environment.elasticbeanstalk.com/health

# Chat endpoint test
curl -X POST https://your-eb-environment.elasticbeanstalk.com/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "test"}'
```

### **Logs**
```bash
# Backend logs
eb logs

# Lambda logs
aws logs tail /aws/lambda/alexa-chatgpt-skill --follow
```

## 💰 **Cost Optimization**

### **Instance Types**
- **Development**: `t3.micro` ($8-15/month)
- **Production**: `t3.small` ($15-30/month)

### **Lambda Settings**
- **Memory**: 256MB
- **Timeout**: 30 seconds
- **Cost**: ~$0.50/month for moderate usage

## 🆘 **Common Issues & Fixes**

| Issue | Solution |
|-------|----------|
| Bedrock Access Denied | Request access in AWS Console |
| CORS Errors | Check CORS config in application.properties |
| Lambda Timeout | Increase timeout to 30 seconds |
| Memory Issues | Increase Lambda memory to 512MB |
| SSL Errors | Use HTTPS in production |

## 📞 **Support Resources**

- **AWS Documentation**: https://docs.aws.amazon.com/
- **Elastic Beanstalk**: https://docs.aws.amazon.com/elasticbeanstalk/
- **Alexa Skills**: https://developer.amazon.com/alexa
- **Bedrock**: https://docs.aws.amazon.com/bedrock/

## 🎯 **Next Steps**

1. **Set up AWS credentials**
2. **Request Bedrock access**
3. **Update configuration files**
4. **Deploy with `./deploy-eb.sh`**
5. **Test endpoints**
6. **Configure Alexa skill**
7. **Monitor and optimize**

