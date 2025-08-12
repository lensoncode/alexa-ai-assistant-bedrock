# AWS User Permissions Guide

This guide covers all the AWS permissions you need to create a user for your Alexa ChatGPT integration.

## 🎯 **Quick Setup**

### **Option 1: Create Admin User (Easiest)**
```bash
# Create admin user with full access (for development/testing)
aws iam create-user --user-name alexa-chatgpt-admin
aws iam attach-user-policy --user-name alexa-chatgpt-admin --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

### **Option 2: Create Restricted User (Recommended for Production)**
Follow the detailed permissions below for a secure, least-privilege approach.

## 🔐 **Required AWS Services & Permissions**

### **1. Elastic Beanstalk**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "elasticbeanstalk:*",
        "ec2:*",
        "ecs:*",
        "ecr:*",
        "elasticloadbalancing:*",
        "autoscaling:*",
        "cloudwatch:*",
        "s3:*",
        "sns:*",
        "cloudformation:*",
        "rds:*",
        "sqs:*",
        "logs:*"
      ],
      "Resource": "*"
    }
  ]
}
```

### **2. Lambda**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lambda:*",
        "iam:CreateRole",
        "iam:AttachRolePolicy",
        "iam:PutRolePolicy",
        "iam:GetRole",
        "iam:PassRole"
      ],
      "Resource": "*"
    }
  ]
}
```

### **3. IAM (Identity and Access Management)**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:DeleteRole",
        "iam:GetRole",
        "iam:PutRolePolicy",
        "iam:DeleteRolePolicy",
        "iam:AttachRolePolicy",
        "iam:DetachRolePolicy",
        "iam:CreatePolicy",
        "iam:DeletePolicy",
        "iam:GetPolicy",
        "iam:GetPolicyVersion",
        "iam:ListPolicyVersions",
        "iam:CreatePolicyVersion",
        "iam:DeletePolicyVersion",
        "iam:ListAttachedRolePolicies",
        "iam:ListRolePolicies",
        "iam:PassRole",
        "iam:TagRole",
        "iam:UntagRole"
      ],
      "Resource": "*"
    }
  ]
}
```

### **4. AWS Bedrock**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel",
        "bedrock:ListFoundationModels",
        "bedrock:GetFoundationModel"
      ],
      "Resource": [
        "arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0"
      ]
    }
  ]
}
```

### **5. CloudWatch Logs**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams",
        "logs:GetLogEvents",
        "logs:FilterLogEvents",
        "logs:DeleteLogGroup",
        "logs:DeleteLogStream"
      ],
      "Resource": "*"
    }
  ]
}
```

### **6. S3 (Simple Storage Service)**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:CreateBucket",
        "s3:DeleteBucket",
        "s3:GetBucketLocation",
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:GetBucketPolicy",
        "s3:PutBucketPolicy",
        "s3:DeleteBucketPolicy"
      ],
      "Resource": "*"
    }
  ]
}
```

## 🛠️ **Complete IAM Policy**

### **Combined Policy for Alexa ChatGPT User**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ElasticBeanstalkAccess",
      "Effect": "Allow",
      "Action": [
        "elasticbeanstalk:*",
        "ec2:*",
        "elasticloadbalancing:*",
        "autoscaling:*",
        "cloudformation:*",
        "rds:*",
        "sqs:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "LambdaAccess",
      "Effect": "Allow",
      "Action": [
        "lambda:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "IAMAccess",
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:DeleteRole",
        "iam:GetRole",
        "iam:PutRolePolicy",
        "iam:DeleteRolePolicy",
        "iam:AttachRolePolicy",
        "iam:DetachRolePolicy",
        "iam:CreatePolicy",
        "iam:DeletePolicy",
        "iam:GetPolicy",
        "iam:GetPolicyVersion",
        "iam:ListPolicyVersions",
        "iam:CreatePolicyVersion",
        "iam:DeletePolicyVersion",
        "iam:ListAttachedRolePolicies",
        "iam:ListRolePolicies",
        "iam:PassRole",
        "iam:TagRole",
        "iam:UntagRole"
      ],
      "Resource": "*"
    },
    {
      "Sid": "BedrockAccess",
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel",
        "bedrock:ListFoundationModels",
        "bedrock:GetFoundationModel"
      ],
      "Resource": [
        "arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0"
      ]
    },
    {
      "Sid": "CloudWatchAccess",
      "Effect": "Allow",
      "Action": [
        "cloudwatch:*",
        "logs:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "S3Access",
      "Effect": "Allow",
      "Action": [
        "s3:CreateBucket",
        "s3:DeleteBucket",
        "s3:GetBucketLocation",
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:GetBucketPolicy",
        "s3:PutBucketPolicy",
        "s3:DeleteBucketPolicy"
      ],
      "Resource": "*"
    },
    {
      "Sid": "SNSAccess",
      "Effect": "Allow",
      "Action": [
        "sns:*"
      ],
      "Resource": "*"
    }
  ]
}
```

## 🚀 **Step-by-Step User Creation**

### **1. Create the User**
```bash
# Create user
aws iam create-user --user-name alexa-chatgpt-user

# Create access keys
aws iam create-access-key --user-name alexa-chatgpt-user
```

### **2. Create and Attach Policy**
```bash
# Create policy file
cat > alexa-chatgpt-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ElasticBeanstalkAccess",
      "Effect": "Allow",
      "Action": [
        "elasticbeanstalk:*",
        "ec2:*",
        "elasticloadbalancing:*",
        "autoscaling:*",
        "cloudformation:*",
        "rds:*",
        "sqs:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "LambdaAccess",
      "Effect": "Allow",
      "Action": [
        "lambda:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "IAMAccess",
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:DeleteRole",
        "iam:GetRole",
        "iam:PutRolePolicy",
        "iam:DeleteRolePolicy",
        "iam:AttachRolePolicy",
        "iam:DetachRolePolicy",
        "iam:CreatePolicy",
        "iam:DeletePolicy",
        "iam:GetPolicy",
        "iam:GetPolicyVersion",
        "iam:ListPolicyVersions",
        "iam:CreatePolicyVersion",
        "iam:DeletePolicyVersion",
        "iam:ListAttachedRolePolicies",
        "iam:ListRolePolicies",
        "iam:PassRole",
        "iam:TagRole",
        "iam:UntagRole"
      ],
      "Resource": "*"
    },
    {
      "Sid": "BedrockAccess",
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel",
        "bedrock:ListFoundationModels",
        "bedrock:GetFoundationModel"
      ],
      "Resource": [
        "arn:aws:bedrock:eu-central-1::foundation-model/anthropic.claude-3-haiku-20240307-v1:0"
      ]
    },
    {
      "Sid": "CloudWatchAccess",
      "Effect": "Allow",
      "Action": [
        "cloudwatch:*",
        "logs:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "S3Access",
      "Effect": "Allow",
      "Action": [
        "s3:CreateBucket",
        "s3:DeleteBucket",
        "s3:GetBucketLocation",
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:GetBucketPolicy",
        "s3:PutBucketPolicy",
        "s3:DeleteBucketPolicy"
      ],
      "Resource": "*"
    },
    {
      "Sid": "SNSAccess",
      "Effect": "Allow",
      "Action": [
        "sns:*"
      ],
      "Resource": "*"
    }
  ]
}
EOF

# Create the policy
aws iam create-policy \
  --policy-name AlexaChatGPTPolicy \
  --policy-document file://alexa-chatgpt-policy.json

# Attach policy to user
aws iam attach-user-policy \
  --user-name alexa-chatgpt-user \
  --policy-arn arn:aws:iam::YOUR_ACCOUNT_ID:policy/AlexaChatGPTPolicy
```

### **3. Configure AWS CLI**
```bash
# Configure with new credentials
aws configure

# Enter the following:
# AWS Access Key ID: [from step 1]
# AWS Secret Access Key: [from step 1]
# Default region name: eu-central-1
# Default output format: json
```

## 🔍 **Permission Verification**

### **Test Each Service**
```bash
# Test Elastic Beanstalk
aws elasticbeanstalk describe-applications

# Test Lambda
aws lambda list-functions

# Test IAM
aws iam list-roles

# Test Bedrock
aws bedrock list-foundation-models --region eu-central-1

# Test CloudWatch
aws logs describe-log-groups

# Test S3
aws s3 ls
```

## ⚠️ **Important Notes**

### **Bedrock Access**
- **Bedrock requires explicit access request** in the AWS Console
- Go to AWS Bedrock Console → Model access → Request model access
- Request access to: `anthropic.claude-3-haiku-20240307-v1:0`

### **Region-Specific Permissions**
- All permissions are configured for `eu-central-1`
- Update ARNs if using different regions

### **Security Best Practices**
1. **Use least privilege**: Only grant necessary permissions
2. **Rotate access keys**: Regularly update access keys
3. **Monitor usage**: Use CloudTrail to track API calls
4. **Use MFA**: Enable multi-factor authentication
5. **Tag resources**: Tag all resources for cost tracking

## 🆘 **Troubleshooting**

### **Common Permission Errors**

| Error | Solution |
|-------|----------|
| `AccessDenied: User is not authorized` | Check IAM policy attachment |
| `Bedrock access not granted` | Request model access in Bedrock console |
| `Cannot create role` | Ensure IAM permissions include role creation |
| `Cannot pass role` | Add `iam:PassRole` permission |

### **Debug Commands**
```bash
# Check user policies
aws iam list-attached-user-policies --user-name alexa-chatgpt-user

# Check policy details
aws iam get-policy --policy-arn arn:aws:iam::YOUR_ACCOUNT_ID:policy/AlexaChatGPTPolicy

# Test specific permission
aws sts get-caller-identity
```

## 📋 **Quick Setup Script**

### **Automated User Creation**
```bash
#!/bin/bash

# Set variables
USER_NAME="alexa-chatgpt-user"
POLICY_NAME="AlexaChatGPTPolicy"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "Creating AWS user for Alexa ChatGPT integration..."

# Create user
aws iam create-user --user-name $USER_NAME

# Create access key
ACCESS_KEY=$(aws iam create-access-key --user-name $USER_NAME --query 'AccessKey.{AccessKeyId:AccessKeyId,SecretAccessKey:SecretAccessKey}' --output json)

echo "User created successfully!"
echo "Access Key: $(echo $ACCESS_KEY | jq -r '.AccessKeyId')"
echo "Secret Key: $(echo $ACCESS_KEY | jq -r '.SecretAccessKey')"
echo ""
echo "Next steps:"
echo "1. Request Bedrock access in AWS Console"
echo "2. Configure AWS CLI with new credentials"
echo "3. Run: aws configure"
echo "4. Test with: aws bedrock list-foundation-models --region eu-central-1"
```

## 🎯 **Next Steps After User Creation**

1. **Request Bedrock Access**: Go to AWS Bedrock Console
2. **Configure AWS CLI**: Use the new credentials
3. **Test Permissions**: Run verification commands
4. **Deploy Application**: Use `./deploy-eb.sh`
5. **Monitor Usage**: Set up CloudWatch alarms

## 💡 **Alternative: AWS CLI Profile**

If you want to keep your existing AWS setup, create a profile:

```bash
# Add to ~/.aws/credentials
[alexa-chatgpt]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY

# Add to ~/.aws/config
[profile alexa-chatgpt]
region = eu-central-1
output = json

# Use with --profile flag
aws bedrock list-foundation-models --region eu-central-1 --profile alexa-chatgpt
```
