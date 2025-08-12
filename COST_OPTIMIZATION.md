# Cost Optimization Guide

## 💰 Current Cost Breakdown

### Monthly Costs (EU Central)
- **Elastic Beanstalk (t3.micro)**: ~$8-12/month
- **Lambda**: ~$5-10/month (very low usage)
- **Bedrock (Haiku)**: ~$2-10/month (much cheaper than Sonnet)
- **CloudWatch**: ~$5-10/month

**Total**: ~$20-42/month

## 🎯 How to Make It Much Cheaper

### Option 1: Development/Testing Setup (~$15-25/month)

```bash
# Use t3.micro instead of t3.small
eb create alexa-chatgpt-backend-dev \
    --instance-type t3.micro \
    --single-instance \
    --envvars AWS_REGION=eu-central-1
```

**Cost**: ~$8-12/month for EB + ~$5-10 Lambda + ~$2-10 Bedrock = **~$15-32/month**

### Option 2: Local Development (FREE)

```bash
# Run locally for development
cd java-backend-springboot
mvn spring-boot:run

# Only use AWS for:
# - Bedrock API calls (~$2-10/month)
# - Lambda for Alexa skill (~$5-10/month)
```

**Cost**: ~$7-20/month (only Bedrock + Lambda)

### Option 3: Serverless Only (~$10-20/month)

Replace Elastic Beanstalk with AWS Lambda for the backend:

```java
// Convert Spring Boot to Lambda function
@SpringBootApplication
public class LambdaApplication {
    // Lambda handler
}
```

**Cost**: ~$5-10 Lambda backend + ~$5-10 Lambda skill + ~$2-10 Bedrock = **~$12-30/month**

## 🚀 Recommended Setup by Use Case

### For Development/Testing
- **Use**: t3.micro instance
- **Cost**: ~$15-32/month
- **Command**: `eb create --instance-type t3.micro`

### For Production (Low Traffic)
- **Use**: t3.micro instance
- **Cost**: ~$20-42/month
- **Command**: `eb create --instance-type t3.micro`

### For Production (High Traffic)
- **Use**: Auto-scaling with t3.micro
- **Cost**: ~$30-100/month
- **Command**: `eb create --instance-type t3.micro --envvars MIN_INSTANCES=1,MAX_INSTANCES=3`

## 💡 Cost Optimization Tips

### 1. **Right-size Your Instance**
```bash
# For development
eb create --instance-type t3.micro

# For production
eb create --instance-type t3.small
```

### 2. **Use Spot Instances (Save 60-90%)**
```yaml
# In .ebextensions/04-spot-instances.config
option_settings:
  aws:autoscaling:launchconfiguration:
    SpotPrice: "0.01"
```

### 3. **Optimize Bedrock Usage**
- Cache responses for common questions
- Use shorter prompts
- Implement rate limiting

### 4. **Monitor and Scale Down**
```bash
# Scale down when not in use
eb setenv MIN_INSTANCES=0 MAX_INSTANCES=1

# Scale up when needed
eb setenv MIN_INSTANCES=1 MAX_INSTANCES=3
```

## 📊 Cost Comparison

| Setup | Monthly Cost | Best For |
|-------|-------------|----------|
| **Local Development** | ~$7-20 | Development, testing |
| **t3.micro** | ~$15-32 | Development, low traffic |
| **t3.micro Production** | ~$20-42 | Production, medium traffic |
| **Auto-scaling** | ~$30-100 | Production, high traffic |

## 🎯 Recommendation

**For your use case, start with t3.micro**:

```bash
# Update deployment script to use t3.micro
sed -i 's/t3.small/t3.micro/g' deploy-eb.sh

# Deploy with micro instance
./deploy-eb.sh
```

**This will cost you only ~$15-32/month instead of $40-110/month!**

## 💰 Why It's "Expensive"

The "high" cost comes from:
1. **Always-on server** (Elastic Beanstalk instance)
2. **AWS Bedrock API calls** (Claude 3 Haiku is more cost-effective)
3. **Managed services** (AWS handles infrastructure)

## 🚀 Cheapest Alternative

If you want the absolute cheapest option:

```bash
# Run locally + only use AWS for Bedrock
cd java-backend-springboot
mvn spring-boot:run

# Only pay for:
# - Bedrock API calls (~$2-10/month)
# - Lambda for Alexa skill (~$5-10/month)
# Total: ~$7-20/month
```

**This is actually very reasonable for an AI-powered Alexa skill!**
