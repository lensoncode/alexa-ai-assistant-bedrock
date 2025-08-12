# Quick Start Guide

## 🚀 Deploy Your Alexa ChatGPT Integration in Minutes

This project provides a complete Alexa ChatGPT integration using AWS Elastic Beanstalk and AWS Bedrock.

## 📁 Project Structure

```
alexa-chatgpt-java/
├── java-backend-springboot/          # Spring Boot backend
│   ├── src/main/java/               # Java source code
│   ├── src/main/resources/          # Configuration files
│   ├── .ebextensions/               # Elastic Beanstalk config
│   └── pom.xml                      # Maven dependencies
├── alexa-skill-nodejs/              # Alexa skill (Lambda)
│   ├── index.js                     # Skill logic
│   ├── package.json                 # Node.js dependencies
│   └── skill-package/               # Alexa skill config
├── deploy-eb.sh                     # Automated deployment script
├── test.sh                          # Testing script
├── README.md                        # Main documentation
├── ELASTIC_BEANSTALK_DEPLOYMENT.md  # Detailed EB guide
├── EU_SETUP.md                      # EU Central specific setup
└── DEPLOYMENT_COMPARISON.md         # Deployment options
```

## ⚡ Quick Deployment

### 1. Prerequisites
```bash
# Install tools
aws configure
pip install awsebcli
export AWS_REGION=eu-central-1
```

### 2. Deploy Everything
```bash
./deploy-eb.sh
```

### 3. Test
```bash
# Test backend
curl -X POST http://your-eb-url/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello!"}'

# Test Alexa skill
# Say: "Alexa, ask AI Assistant what is AI?"
```

## 💰 Cost
- **Monthly**: ~$20-42 (t3.micro instance + Haiku)
- **Development**: ~$15-32/month
- **Local**: ~$7-20/month (run locally)
- **Components**: Elastic Beanstalk + Lambda + Bedrock (Haiku)

## 🎯 What You Get
- ✅ Spring Boot backend with AWS Bedrock integration
- ✅ Alexa skill with Lambda deployment
- ✅ Automatic configuration and testing
- ✅ EU Central region support
- ✅ Production-ready setup

## 📚 Documentation
- **Main Guide**: `README.md`
- **EB Deployment**: `ELASTIC_BEANSTALK_DEPLOYMENT.md`
- **EU Setup**: `EU_SETUP.md`
- **Testing**: `test.sh`

## 🚀 Ready to Deploy?

```bash
./deploy-eb.sh
```

That's it! Your Alexa ChatGPT integration will be live in minutes! 🎉
