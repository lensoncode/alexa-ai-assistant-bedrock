# AWS Elastic Beanstalk Deployment Guide

This guide covers deploying the Alexa ChatGPT integration using AWS Elastic Beanstalk for the backend and Lambda for the Alexa skill.

## Architecture

```
Alexa Device → Alexa Skill (Lambda) → Elastic Beanstalk (Spring Boot) → AWS Bedrock (Claude)
```

## Prerequisites

- AWS Account with access to:
  - AWS Bedrock (Claude 3 Haiku in eu-central-1)
  - AWS Lambda
  - Amazon Alexa Developer Console
- AWS CLI configured
- Java 17 or higher
- Maven

## Step-by-Step Deployment

### Step 1: Prepare Your Environment

```bash
# Install AWS CLI and configure
aws configure

# Set your region
export AWS_REGION=eu-central-1
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Install Elastic Beanstalk CLI
pip install awsebcli
```

### Step 2: Build the Spring Boot Application

```bash
cd java-backend-springboot

# Build the application
mvn clean package -DskipTests

# The JAR file will be created in target/alexa-chatgpt-backend-1.0.0.jar
```

### Step 3: Initialize Elastic Beanstalk Application

```bash
# Initialize EB application
eb init alexa-chatgpt-backend \
    --platform java-17 \
    --region eu-central-1

# Create environment
eb create alexa-chatgpt-backend-prod \
    --instance-type t3.small \
    --single-instance \
    --envvars AWS_REGION=eu-central-1
```

### Step 4: Configure Environment Variables

Create a `.ebextensions/01-environment.config` file:

```yaml
option_settings:
  aws:elasticbeanstalk:application:environment:
    AWS_REGION: eu-central-1
    SERVER_PORT: 8080
  aws:elasticbeanstalk:container:java:
    Xms: 256m
    Xmx: 512m
```

### Step 5: Deploy to Elastic Beanstalk

```bash
# Deploy the application
eb deploy

# Get the application URL
eb status
```

### Step 6: Deploy Alexa Skill Lambda

```bash
cd ../alexa-skill-nodejs

# Install dependencies
npm install

# Create deployment package
zip -r alexa-skill.zip . -x "node_modules/*" "*.git*"

# Get the Elastic Beanstalk URL
EB_URL=$(cd ../java-backend-springboot && eb status | grep CNAME | awk '{print $2}')

# Create Lambda function
aws lambda create-function \
    --function-name alexa-chatgpt-skill \
    --runtime nodejs18.x \
    --role arn:aws:iam::${AWS_ACCOUNT_ID}:role/lambda-execution-role \
    --handler index.handler \
    --zip-file fileb://alexa-skill.zip \
    --region eu-central-1

# Update environment variables with EB URL
aws lambda update-function-configuration \
    --function-name alexa-chatgpt-skill \
    --environment Variables="{BACKEND_HOST=${EB_URL},BACKEND_PORT=80,BACKEND_PROTOCOL=http}" \
    --region eu-central-1
```

### Step 7: Configure Alexa Skill

```bash
# Install Alexa CLI
npm install -g ask-cli

# Configure Alexa CLI
ask configure

# Deploy skill
ask deploy
```

## Required IAM Roles

### 1. Lambda Execution Role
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
            "Resource": "arn:aws:logs:eu-central-1:*:*"
        }
    ]
}
```

### 2. Elastic Beanstalk Instance Role
The instance role needs Bedrock permissions:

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

## Configuration Files

### 1. `.ebextensions/01-environment.config`
```yaml
option_settings:
  aws:elasticbeanstalk:application:environment:
    AWS_REGION: eu-central-1
    SERVER_PORT: 8080
  aws:elasticbeanstalk:container:java:
    Xms: 256m
    Xmx: 512m
  aws:autoscaling:launchconfiguration:
    IamInstanceProfile: aws-elasticbeanstalk-ec2-role
```

### 2. `.ebextensions/02-security.config`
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
```

## Testing

### Test Backend
```bash
# Get your EB URL
EB_URL=$(eb status | grep CNAME | awk '{print $2}')

# Test health endpoint
curl http://${EB_URL}/health

# Test chat endpoint
curl -X POST http://${EB_URL}/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello from Elastic Beanstalk!"}'
```

### Test Alexa Skill
- Use Alexa Developer Console simulator
- Say: "Alexa, ask AI Assistant what is artificial intelligence?"

## Monitoring

### Elastic Beanstalk Monitoring
- **Health**: Check EB console for application health
- **Logs**: View logs in EB console or CloudWatch
- **Metrics**: CPU, memory, request count

### Lambda Monitoring
- **CloudWatch Logs**: View Lambda execution logs
- **Metrics**: Duration, errors, invocations

## Cost Estimation

### Monthly Costs (EU Central)
- **Elastic Beanstalk**: ~$20-40 (t3.small instance)
- **Lambda**: ~$5-10 (low usage)
- **Bedrock**: ~$10-50 (depending on usage)
- **CloudWatch**: ~$5-10

**Total**: ~$40-110/month (much cheaper than ECS!)

## Advantages of Elastic Beanstalk

1. **Simpler Setup**: No need to manage containers or orchestration
2. **Auto Scaling**: Built-in auto scaling capabilities
3. **Health Monitoring**: Automatic health checks and recovery
4. **Easy Updates**: Simple deployment process
5. **Cost Effective**: Lower costs compared to ECS
6. **Managed Service**: AWS handles infrastructure management

## Troubleshooting

### Common Issues

1. **Application Not Starting**:
   - Check EB logs in console
   - Verify JAR file is correct
   - Check environment variables

2. **Bedrock Access Denied**:
   - Verify IAM role has Bedrock permissions
   - Check region configuration
   - Ensure model access is approved

3. **Lambda Timeout**:
   - Increase Lambda timeout
   - Check EB URL is correct
   - Verify network connectivity

### Useful Commands

```bash
# View EB logs
eb logs

# SSH into EB instance
eb ssh

# Check EB status
eb status

# Update environment variables
eb setenv AWS_REGION=eu-central-1

# Deploy updates
eb deploy
```

## Next Steps

1. **Add HTTPS**: Configure SSL certificate
2. **Auto Scaling**: Configure auto scaling rules
3. **Monitoring**: Set up CloudWatch alarms
4. **CI/CD**: Set up automated deployments
5. **Custom Domain**: Configure custom domain name

## Comparison: Elastic Beanstalk vs ECS

| Feature | Elastic Beanstalk | ECS/Fargate |
|---------|------------------|-------------|
| Setup Complexity | Simple | Complex |
| Container Management | No | Yes |
| Cost | Lower | Higher |
| Auto Scaling | Built-in | Manual |
| Load Balancing | Automatic | Manual |
| Monitoring | Basic | Advanced |
| Customization | Limited | High |

For your use case, **Elastic Beanstalk is the better choice** due to its simplicity and cost-effectiveness.
