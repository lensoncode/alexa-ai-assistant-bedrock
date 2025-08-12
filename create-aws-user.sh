#!/bin/bash

# AWS User Creation Script for Alexa ChatGPT Integration
# This script creates a new AWS user with all necessary permissions

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if AWS CLI is installed
check_aws_cli() {
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        echo "Installation guide: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html"
        exit 1
    fi
    print_success "AWS CLI is installed"
}

# Check if AWS credentials are configured
check_aws_credentials() {
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS credentials are not configured or invalid."
        echo "Please run 'aws configure' first with an admin account."
        exit 1
    fi
    print_success "AWS credentials are valid"
}

# Get account ID
get_account_id() {
    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    print_status "Using AWS Account ID: $ACCOUNT_ID"
}

# Set variables
USER_NAME="alexa-chatgpt-user"
POLICY_NAME="AlexaChatGPTPolicy"
REGION="eu-central-1"

# Create IAM policy document
create_policy_document() {
    print_status "Creating IAM policy document..."
    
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
    
    print_success "Policy document created: alexa-chatgpt-policy.json"
}

# Check if user already exists
check_user_exists() {
    if aws iam get-user --user-name $USER_NAME &> /dev/null; then
        print_warning "User '$USER_NAME' already exists"
        read -p "Do you want to continue and create new access keys? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Exiting..."
            exit 0
        fi
    fi
}

# Create IAM user
create_user() {
    print_status "Creating IAM user: $USER_NAME"
    
    if ! aws iam get-user --user-name $USER_NAME &> /dev/null; then
        aws iam create-user --user-name $USER_NAME
        print_success "User '$USER_NAME' created successfully"
    else
        print_status "User '$USER_NAME' already exists"
    fi
}

# Create IAM policy
create_policy() {
    print_status "Creating IAM policy: $POLICY_NAME"
    
    # Check if policy already exists
    if aws iam get-policy --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME &> /dev/null; then
        print_warning "Policy '$POLICY_NAME' already exists"
        read -p "Do you want to update the existing policy? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            # Create new policy version
            aws iam create-policy-version \
                --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME \
                --policy-document file://alexa-chatgpt-policy.json \
                --set-as-default
            print_success "Policy '$POLICY_NAME' updated successfully"
        fi
    else
        aws iam create-policy \
            --policy-name $POLICY_NAME \
            --policy-document file://alexa-chatgpt-policy.json
        print_success "Policy '$POLICY_NAME' created successfully"
    fi
}

# Attach policy to user
attach_policy() {
    print_status "Attaching policy to user..."
    
    # Check if policy is already attached
    if aws iam list-attached-user-policies --user-name $USER_NAME --query "AttachedPolicies[?PolicyName=='$POLICY_NAME']" --output text | grep -q "$POLICY_NAME"; then
        print_status "Policy is already attached to user"
    else
        aws iam attach-user-policy \
            --user-name $USER_NAME \
            --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME
        print_success "Policy attached to user successfully"
    fi
}

# Create access keys
create_access_keys() {
    print_status "Creating access keys for user..."
    
    # Delete existing access keys if any
    EXISTING_KEYS=$(aws iam list-access-keys --user-name $USER_NAME --query "AccessKeyMetadata[].AccessKeyId" --output text)
    if [ ! -z "$EXISTING_KEYS" ]; then
        print_warning "Existing access keys found. Deleting old keys..."
        for key in $EXISTING_KEYS; do
            aws iam delete-access-key --user-name $USER_NAME --access-key-id $key
        done
    fi
    
    # Create new access key
    ACCESS_KEY_OUTPUT=$(aws iam create-access-key --user-name $USER_NAME)
    ACCESS_KEY_ID=$(echo $ACCESS_KEY_OUTPUT | jq -r '.AccessKey.AccessKeyId')
    SECRET_ACCESS_KEY=$(echo $ACCESS_KEY_OUTPUT | jq -r '.AccessKey.SecretAccessKey')
    
    print_success "Access keys created successfully"
}

# Display credentials
display_credentials() {
    echo
    echo "=========================================="
    echo "AWS USER CREATION COMPLETED SUCCESSFULLY"
    echo "=========================================="
    echo
    echo "User Name: $USER_NAME"
    echo "Access Key ID: $ACCESS_KEY_ID"
    echo "Secret Access Key: $SECRET_ACCESS_KEY"
    echo "Region: $REGION"
    echo
    echo "=========================================="
    echo "NEXT STEPS:"
    echo "=========================================="
    echo
    echo "1. Request Bedrock Access:"
    echo "   - Go to AWS Bedrock Console"
    echo "   - Navigate to Model access"
    echo "   - Request access to: anthropic.claude-3-haiku-20240307-v1:0"
    echo
    echo "2. Configure AWS CLI:"
    echo "   aws configure"
    echo "   # Enter the credentials above"
    echo "   # Region: eu-central-1"
    echo "   # Output format: json"
    echo
    echo "3. Test the setup:"
    echo "   aws bedrock list-foundation-models --region eu-central-1"
    echo
    echo "4. Deploy your application:"
    echo "   ./deploy-eb.sh"
    echo
    echo "=========================================="
    echo "SECURITY NOTES:"
    echo "=========================================="
    echo
    echo "⚠️  IMPORTANT: Save these credentials securely!"
    echo "⚠️  Never commit them to version control!"
    echo "⚠️  Consider using AWS Secrets Manager for production"
    echo
    echo "=========================================="
}

# Clean up temporary files
cleanup() {
    if [ -f "alexa-chatgpt-policy.json" ]; then
        rm alexa-chatgpt-policy.json
        print_status "Cleaned up temporary files"
    fi
}

# Main function
main() {
    echo "AWS User Creation Script for Alexa ChatGPT Integration"
    echo "======================================================"
    echo
    
    # Run all functions
    check_aws_cli
    check_aws_credentials
    get_account_id
    create_policy_document
    check_user_exists
    create_user
    create_policy
    attach_policy
    create_access_keys
    display_credentials
    cleanup
    
    print_success "Setup completed successfully!"
}

# Handle script interruption
trap cleanup EXIT

# Run main function
main "$@"
