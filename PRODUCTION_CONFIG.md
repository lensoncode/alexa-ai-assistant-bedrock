# Production Configuration Guide

This guide covers all the production configurations needed for your Alexa ChatGPT integration.

## 🏗️ **Architecture Overview**

```
Alexa Device → Alexa Skill (Lambda) → Spring Boot Backend (EB) → AWS Bedrock
```

## 📋 **Configuration Checklist**

### **1. AWS Account Setup**
- [ ] AWS Account with billing enabled
- [ ] IAM User with appropriate permissions
- [ ] AWS CLI configured
- [ ] Bedrock access granted in eu-central-1

### **2. Backend Configuration (Spring Boot)**
- [ ] Environment variables
- [ ] Elastic Beanstalk settings
- [ ] Security groups
- [ ] IAM roles and policies

### **3. Alexa Skill Configuration**
- [ ] Lambda function settings
- [ ] Environment variables
- [ ] Skill manifest
- [ ] Interaction model

### **4. Network & Security**
- [ ] VPC configuration
- [ ] Security groups
- [ ] SSL/TLS certificates
- [ ] CORS settings

## 🔧 **Backend Configuration (Spring Boot)**

### **Environment Variables**

#### **Required Environment Variables**
```bash
# AWS Configuration
AWS_REGION=eu-central-1
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key

# Server Configuration
SERVER_PORT=8080
JAVA_HOME=/usr/lib/jvm/java-17-amazon-corretto

# Bedrock Configuration
AWS_BEDROCK_MODEL_ID=anthropic.claude-3-haiku-20240307-v1:0

# Application Configuration
SPRING_PROFILES_ACTIVE=production
LOGGING_LEVEL_ROOT=INFO
```

#### **Optional Environment Variables**
```bash
# Performance Tuning
JAVA_OPTS=-Xms256m -Xmx512m -XX:+UseG1GC

# Monitoring
ENABLE_METRICS=true
ENABLE_HEALTH_CHECKS=true

# Security
ENABLE_CORS=true
ALLOWED_ORIGINS=https://your-domain.com
```

### **Elastic Beanstalk Configuration**

#### **01-environment.config**
```yaml
option_settings:
  aws:elasticbeanstalk:application:environment:
    AWS_REGION: eu-central-1
    SERVER_PORT: 8080
    SPRING_PROFILES_ACTIVE: production
    LOGGING_LEVEL_ROOT: INFO
  aws:elasticbeanstalk:container:java:
    Xms: 256m
    Xmx: 512m
    Xss: 256k
  aws:autoscaling:launchconfiguration:
    IamInstanceProfile: aws-elasticbeanstalk-ec2-role
    InstanceType: t3.micro
  aws:elasticbeanstalk:environment:
    EnvironmentType: SingleInstance
    ServiceRole: aws-elasticbeanstalk-service-role
  aws:elasticbeanstalk:application:environment:
    JAVA_HOME: /usr/lib/jvm/java-17-amazon-corretto
```

#### **02-security.config**
```yaml
Resources:
  AWSEBSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Security group for Alexa ChatGPT backend
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 80
          ToPort: 80
          CidrIp: 0.0.0.0/0
        - IpProtocol: tcp
          FromPort: 443
          ToPort: 443
          CidrIp: 0.0.0.0/0
        - IpProtocol: tcp
          FromPort: 8080
          ToPort: 8080
          CidrIp: 0.0.0.0/0
```

#### **03-bedrock-permissions.config**
```yaml
Resources:
  BedrockInvokePolicy:
    Type: AWS::IAM::Policy
    Properties:
      PolicyName: BedrockInvokePolicy
      PolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: Allow
            Action:
              - bedrock:InvokeModel
            Resource:
              - arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0
      Roles:
        - aws-elasticbeanstalk-ec2-role
```

### **Application Properties (application.properties)**
```properties
# Server Configuration
server.port=8080
server.servlet.context-path=/

# Logging
logging.level.com.lensoncode.chatgpt=INFO
logging.level.org.springframework.web=INFO
logging.level.software.amazon.awssdk=INFO
logging.pattern.console=%d{yyyy-MM-dd HH:mm:ss} - %msg%n

# AWS Configuration
aws.region=eu-central-1
aws.bedrock.model.id=anthropic.claude-3-haiku-20240307-v1:0

# Actuator endpoints
management.endpoints.web.exposure.include=health,info,metrics
management.endpoint.health.show-details=always
management.endpoint.health.show-components=always

# CORS Configuration
spring.web.cors.allowed-origins=*
spring.web.cors.allowed-methods=GET,POST,PUT,DELETE,OPTIONS
spring.web.cors.allowed-headers=*
spring.web.cors.allow-credentials=true

# Performance
spring.jpa.hibernate.ddl-auto=none
spring.jpa.show-sql=false
```

## 🎤 **Alexa Skill Configuration**

### **Lambda Function Environment Variables**
```bash
# Backend Configuration
BACKEND_HOST=your-eb-environment.elasticbeanstalk.com
BACKEND_PORT=80
BACKEND_PROTOCOL=https

# Skill Configuration
SKILL_NAME=AI Assistant
SKILL_DESCRIPTION=AI assistant powered by Claude 3 Haiku
```

### **Lambda Function Settings**
```json
{
  "Runtime": "nodejs18.x",
  "Handler": "index.handler",
  "MemorySize": 256,
  "Timeout": 30,
  "Environment": {
    "Variables": {
      "BACKEND_HOST": "your-eb-environment.elasticbeanstalk.com",
      "BACKEND_PORT": "80",
      "BACKEND_PROTOCOL": "https"
    }
  }
}
```

### **Skill Manifest (skill.json)**
```json
{
  "manifest": {
    "apis": {
      "custom": {
        "endpoint": {
          "uri": "arn:aws:lambda:eu-central-1:YOUR_ACCOUNT_ID:function:alexa-chatgpt-skill"
        }
      }
    },
    "manifestVersion": "1.0",
    "publishingInformation": {
      "locales": {
        "en-US": {
          "name": "AI Assistant",
          "summary": "AI assistant powered by Claude 3 Haiku",
          "description": "Ask me anything! I'm powered by Claude 3 Haiku and can help with questions, explanations, and more.",
          "keywords": ["AI", "assistant", "Claude", "chat", "help"],
          "examplePhrases": [
            "Ask ChatGPT what is artificial intelligence?",
            "Ask ChatGPT tell me a joke",
            "Ask ChatGPT how does photosynthesis work?"
          ]
        }
      },
      "isAvailableWorldwide": true,
      "testingInstructions": "Test with various questions to ensure responses are appropriate and helpful.",
      "category": "EDUCATION_AND_REFERENCE",
      "distributionCountries": []
    }
  }
}
```

### **Interaction Model (en-US.json)**
```json
{
  "interactionModel": {
    "languageModel": {
      "invocationName": "ai assistant",
      "intents": [
        {
          "name": "AskChatGPTIntent",
          "slots": [
            {
              "name": "question",
              "type": "AMAZON.SearchQuery"
            }
          ],
          "samples": [
            "ask chat gpt {question}",
            "ask {question}",
            "what is {question}",
            "tell me about {question}",
            "explain {question}",
            "how does {question} work"
          ]
        },
        {
          "name": "AMAZON.HelpIntent",
          "samples": []
        },
        {
          "name": "AMAZON.StopIntent",
          "samples": []
        },
        {
          "name": "AMAZON.CancelIntent",
          "samples": []
        }
      ],
      "types": []
    }
  }
}
```

## 🔐 **Security Configuration**

### **IAM Roles and Policies**

#### **Elastic Beanstalk EC2 Role**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel"
      ],
      "Resource": [
        "arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:*"
    }
  ]
}
```

#### **Lambda Execution Role**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:*"
    }
  ]
}
```

### **Security Groups**

#### **Backend Security Group**
```yaml
SecurityGroupIngress:
  - IpProtocol: tcp
    FromPort: 80
    ToPort: 80
    CidrIp: 0.0.0.0/0
  - IpProtocol: tcp
    FromPort: 443
    ToPort: 443
    CidrIp: 0.0.0.0/0
  - IpProtocol: tcp
    FromPort: 8080
    ToPort: 8080
    CidrIp: 0.0.0.0/0
```

## 📊 **Monitoring and Logging**

### **CloudWatch Configuration**
```yaml
# Backend Logging
logging:
  level:
    com.lensoncode.chatgpt: INFO
    org.springframework.web: INFO
    software.amazon.awssdk: INFO

# Lambda Logging
logGroupName: /aws/lambda/alexa-chatgpt-skill
logRetentionInDays: 14
```

### **Health Check Endpoints**
```bash
# Health check
curl https://your-eb-environment.elasticbeanstalk.com/health

# Expected response:
{
  "status": "healthy",
  "service": "alexa-chatgpt-backend",
  "timestamp": "2024-01-01T12:00:00Z"
}
```

## 🚀 **Deployment Configuration**

### **Deployment Script Variables**
```bash
# Update these in deploy-eb.sh
AWS_REGION=eu-central-1
EB_APPLICATION_NAME=alexa-chatgpt-backend
EB_ENVIRONMENT_NAME=alexa-chatgpt-prod
LAMBDA_FUNCTION_NAME=alexa-chatgpt-skill
SKILL_NAME=AI Assistant
```

### **Environment-Specific Configurations**

#### **Development**
```properties
# application-dev.properties
logging.level.root=DEBUG
spring.profiles.active=dev
aws.bedrock.model.id=anthropic.claude-3-haiku-20240307-v1:0
```

#### **Production**
```properties
# application-prod.properties
logging.level.root=INFO
spring.profiles.active=production
aws.bedrock.model.id=anthropic.claude-3-haiku-20240307-v1:0
```

## 🔄 **CI/CD Configuration**

### **GitHub Actions Workflow**
```yaml
name: Deploy to AWS

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Java
        uses: actions/setup-java@v3
        with:
          java-version: '17'
          distribution: 'temurin'
      
      - name: Set up Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v1
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: eu-central-1
      
      - name: Deploy Backend
        run: |
          cd java-backend-springboot
          mvn clean package
          eb deploy
      
      - name: Deploy Lambda
        run: |
          cd alexa-skill-nodejs
          npm install
          zip -r function.zip .
          aws lambda update-function-code --function-name alexa-chatgpt-skill --zip-file fileb://function.zip
```

## 📝 **Configuration Validation**

### **Pre-Deployment Checklist**
- [ ] All environment variables set
- [ ] IAM roles and policies configured
- [ ] Security groups configured
- [ ] SSL certificates valid
- [ ] Bedrock access granted
- [ ] Alexa skill configured
- [ ] Lambda function deployed
- [ ] Health checks passing

### **Post-Deployment Validation**
```bash
# Test backend
curl https://your-eb-environment.elasticbeanstalk.com/health

# Test chat endpoint
curl -X POST https://your-eb-environment.elasticbeanstalk.com/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello, this is a test"}'

# Test Alexa skill
ask simulate -t "ask ai assistant what is AI"
```

## 💡 **Best Practices**

1. **Environment Variables**: Never hardcode sensitive values
2. **Security**: Use least privilege principle for IAM roles
3. **Monitoring**: Set up CloudWatch alarms for errors
4. **Backup**: Regular backups of configuration
5. **Testing**: Test in staging before production
6. **Documentation**: Keep configuration documentation updated
7. **Version Control**: Version control all configuration files
8. **Secrets Management**: Use AWS Secrets Manager for sensitive data

## 🆘 **Troubleshooting**

### **Common Issues**
1. **Bedrock Access Denied**: Request access in AWS Console
2. **CORS Errors**: Check CORS configuration
3. **Timeout Issues**: Increase Lambda timeout
4. **Memory Issues**: Increase Lambda memory allocation
5. **SSL Errors**: Check certificate validity

### **Debug Commands**
```bash
# Check backend logs
eb logs

# Check Lambda logs
aws logs describe-log-groups --log-group-name-prefix /aws/lambda/alexa-chatgpt-skill

# Test Bedrock access
aws bedrock list-foundation-models --region eu-central-1
```

