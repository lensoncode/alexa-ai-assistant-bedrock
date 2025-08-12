# Alexa Skill Deployment Guide

This guide explains how the Alexa skill deployment works and what details are needed.

## 🎯 **What the Deployment Script Does**

### **Current Deployment (`deploy-eb.sh`)**
The current script deploys:
- ✅ **Spring Boot Backend** (Elastic Beanstalk)
- ✅ **Lambda Function** (Alexa skill handler)
- ⚠️ **Alexa Skill** (Manual setup required)

### **What's Missing**
The current script **does NOT** automatically deploy the Alexa skill to the Alexa Developer Console. It only:
1. Deploys the backend
2. Creates the Lambda function
3. Provides you with the Lambda ARN to use manually

## 🔧 **Alexa Skill Details Needed**

### **1. Skill Information**
```json
{
  "skillName": "AI Assistant",
  "invocationName": "ai assistant",
  "description": "AI assistant powered by Claude 3 Haiku",
  "category": "EDUCATION_AND_REFERENCE",
  "keywords": ["AI", "assistant", "Claude", "chat", "help"]
}
```

### **2. Interaction Model**
```json
{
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
        "tell me about {question}"
      ]
    }
  ]
}
```

### **3. Lambda Configuration**
```json
{
  "functionName": "alexa-chatgpt-skill",
  "runtime": "nodejs18.x",
  "handler": "index.handler",
  "environmentVariables": {
    "BACKEND_HOST": "your-eb-environment.elasticbeanstalk.com",
    "BACKEND_PORT": "80",
    "BACKEND_PROTOCOL": "http"
  }
}
```

## 🚀 **Complete Deployment Options**

### **Option 1: Manual Setup (Current)**
```bash
# 1. Deploy backend and Lambda
./deploy-eb.sh

# 2. Get Lambda ARN
aws lambda get-function --function-name alexa-chatgpt-skill --query 'Configuration.FunctionArn' --output text

# 3. Manually create Alexa skill in Developer Console
```

### **Option 2: Automated Setup (Recommended)**
```bash
# Install ASK CLI
npm install -g ask-cli

# Login to Alexa Developer Console
ask init

# Deploy everything automatically
./deploy-complete.sh
```

## 📋 **Manual Alexa Skill Setup**

### **Step 1: Go to Alexa Developer Console**
1. Visit: https://developer.amazon.com/alexa/console/ask
2. Sign in with your Amazon account
3. Click "Create Skill"

### **Step 2: Create Skill**
```
Skill Name: AI Assistant
Default Language: English (US)
Primary Category: Education & Reference
Secondary Category: Productivity
```

### **Step 3: Choose Template**
- Select "Custom" template
- Choose "Start from scratch"

### **Step 4: Configure Interaction Model**
1. Go to "Interaction Model" → "Intents"
2. Add custom intent: `AskChatGPTIntent`
3. Add slot: `question` (type: `AMAZON.SearchQuery`)
4. Add sample utterances:
   - "ask chat gpt {question}"
   - "ask {question}"
   - "what is {question}"
   - "tell me about {question}"

### **Step 5: Configure Endpoint**
1. Go to "Endpoint"
2. Select "AWS Lambda ARN"
3. Enter your Lambda ARN:
   ```
   arn:aws:lambda:eu-central-1:YOUR_ACCOUNT_ID:function:alexa-chatgpt-skill
   ```

### **Step 6: Test**
1. Go to "Test" tab
2. Enable testing for your account
3. Test with: "ask ai assistant what is artificial intelligence?"

## 🔧 **Enhanced Deployment Script**

I've created an enhanced script that includes Alexa skill deployment:

### **Features of Enhanced Script**
- ✅ Deploys backend (Elastic Beanstalk)
- ✅ Deploys Lambda function
- ✅ Updates skill configuration
- ✅ Deploys Alexa skill (if ASK CLI available)
- ✅ Provides complete setup instructions

### **Prerequisites for Enhanced Script**
```bash
# Install ASK CLI
npm install -g ask-cli

# Login to Alexa Developer Console
ask init
```

## 📊 **What the Script Knows About Your Alexa Skill**

### **From Configuration Files**
The script reads these details from your files:

#### **`skill-package/skill.json`**
```json
{
  "name": "AI Assistant",
  "summary": "AI assistant powered by Claude 3 Haiku",
  "description": "Ask me anything! I'm powered by Claude 3 Haiku...",
  "category": "EDUCATION_AND_REFERENCE",
  "keywords": ["AI", "assistant", "Claude", "chat", "help"]
}
```

#### **`skill-package/interactionModels/custom/en-US.json`**
```json
{
  "invocationName": "ai assistant",
  "intents": [
    {
      "name": "AskChatGPTIntent",
      "slots": [{"name": "question", "type": "AMAZON.SearchQuery"}],
      "samples": [
        "ask chat gpt {question}",
        "ask {question}",
        "what is {question}"
      ]
    }
  ]
}
```

### **What Gets Updated Automatically**
- ✅ Lambda ARN in skill configuration
- ✅ Backend URL in Lambda environment variables
- ✅ Account ID in skill manifest

### **What You Can Customize**
- 🔧 Skill name and description
- 🔧 Invocation name
- 🔧 Sample utterances
- 🔧 Keywords and categories
- 🔧 Example phrases

## 🎯 **Testing Your Alexa Skill**

### **1. Test in Developer Console**
```
Test phrase: "ask ai assistant what is artificial intelligence?"
Expected: Alexa should respond with AI explanation
```

### **2. Test on Device**
```
1. Enable skill on your Alexa device
2. Say: "Alexa, open ai assistant"
3. Say: "Ask ChatGPT what is machine learning?"
```

### **3. Debug Issues**
```bash
# Check Lambda logs
aws logs tail /aws/lambda/alexa-chatgpt-skill --follow

# Check backend logs
eb logs

# Test backend directly
curl -X POST http://your-eb-url/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "test"}'
```

## 🔐 **Security Considerations**

### **Lambda Permissions**
- ✅ Basic execution role
- ✅ CloudWatch logs access
- ⚠️ Consider restricting backend access

### **Skill Permissions**
- ✅ No special permissions needed
- ✅ Uses standard Alexa skill permissions

### **Backend Security**
- ✅ CORS configured
- ✅ Health check endpoint
- ⚠️ Consider adding authentication

## 💡 **Best Practices**

### **Skill Development**
1. **Test thoroughly** before publishing
2. **Use clear invocation names**
3. **Provide helpful error messages**
4. **Handle edge cases gracefully**

### **Deployment**
1. **Use staging environment** for testing
2. **Monitor logs** for errors
3. **Set up alerts** for failures
4. **Version control** your skill configuration

### **User Experience**
1. **Clear instructions** in skill description
2. **Multiple ways** to ask questions
3. **Helpful responses** for unclear questions
4. **Graceful error handling**

## 🆘 **Troubleshooting**

### **Common Issues**

| Issue | Solution |
|-------|----------|
| Skill not responding | Check Lambda logs |
| "I'm sorry, I don't understand" | Check intent configuration |
| Backend connection failed | Verify EB URL and Lambda env vars |
| Skill not found | Check invocation name spelling |

### **Debug Commands**
```bash
# Check Lambda function
aws lambda get-function --function-name alexa-chatgpt-skill

# Check Lambda environment variables
aws lambda get-function-configuration --function-name alexa-chatgpt-skill

# Test Lambda directly
aws lambda invoke --function-name alexa-chatgpt-skill --payload '{"test": "data"}' response.json

# Check skill status
ask api get-skill --skill-id YOUR_SKILL_ID
```

## 🎯 **Next Steps**

1. **Choose deployment method**:
   - Manual: Use current script + manual skill setup
   - Automated: Use enhanced script with ASK CLI

2. **Test thoroughly**:
   - Backend endpoints
   - Lambda function
   - Alexa skill interaction

3. **Monitor and optimize**:
   - Set up CloudWatch alarms
   - Monitor response times
   - Optimize for cost and performance

4. **Prepare for production**:
   - Enable HTTPS
   - Set up proper monitoring
   - Consider publishing to Alexa Skills Store

