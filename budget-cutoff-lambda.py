import json
import boto3
import logging

# Set up logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    """
    Lambda function to automatically stop AWS services when budget is exceeded
    """
    try:
        logger.info(f"Budget cutoff triggered! Event: {json.dumps(event)}")
        
        # Prevent infinite recursion from SNS messages
        if 'Records' in event:
            for record in event['Records']:
                if record.get('EventSource') == 'aws:sns':
                    message = json.loads(record['Sns']['Message'])
                    # Skip if this is our own emergency notification
                    if 'SERVICES AUTOMATICALLY STOPPED' in message.get('Subject', ''):
                        logger.info("Skipping - this is our own notification message")
                        return {'statusCode': 200, 'body': 'Skipped duplicate notification'}
        
        # Initialize AWS clients
        eb_client = boto3.client('elasticbeanstalk', region_name='eu-central-1')
        lambda_client = boto3.client('lambda', region_name='eu-central-1')
        
        # Your specific service identifiers - UPDATE THESE VALUES
        EB_APPLICATION_NAME = "YOUR_EB_APPLICATION_NAME"
        EB_ENVIRONMENT_NAME = "YOUR_EB_ENVIRONMENT_NAME"
        LAMBDA_FUNCTION_NAME = "YOUR_LAMBDA_FUNCTION_NAME"
        
        services_stopped = []
        
        # 1. Terminate Elastic Beanstalk Environment
        try:
            logger.info(f"Terminating EB environment: {EB_ENVIRONMENT_NAME}")
            eb_client.terminate_environment(
                EnvironmentName=EB_ENVIRONMENT_NAME
            )
            services_stopped.append(f"Elastic Beanstalk: {EB_ENVIRONMENT_NAME}")
            logger.info("✅ Elastic Beanstalk environment termination initiated")
        except Exception as e:
            logger.error(f"❌ Failed to terminate EB environment: {str(e)}")
        
        # 2. Remove Lambda function trigger (disable Alexa skill)
        try:
            logger.info(f"Removing Alexa trigger from Lambda: {LAMBDA_FUNCTION_NAME}")
            # Remove Alexa Skills Kit permission
            lambda_client.remove_permission(
                FunctionName=LAMBDA_FUNCTION_NAME,
                StatementId="alexa-skills-kit-trigger"
            )
            logger.info("✅ Alexa trigger removed from Lambda")
            services_stopped.append(f"Lambda Alexa trigger: {LAMBDA_FUNCTION_NAME}")
        except lambda_client.exceptions.ResourceNotFoundException:
            logger.warning("⚠️ Lambda function not found or permission already removed")
        except Exception as e:
            logger.error(f"❌ Failed to remove Lambda triggers: {str(e)}")
        
        # 3. Send notification (only if we actually stopped services)
        if services_stopped:
            sns_client = boto3.client('sns', region_name='us-east-1')
            try:
                # Get account ID dynamically
                sts_client = boto3.client('sts')
                account_id = sts_client.get_caller_identity()['Account']
                
                message = f"""
🚨 AWS BUDGET EXCEEDED - SERVICES AUTOMATICALLY STOPPED! 🚨

Budget: alexa-chatgpt-budget ($40.00 threshold)
Action: Emergency service cutoff activated

Services stopped:
{chr(10).join(['• ' + service for service in services_stopped])}

Next steps:
1. Check your AWS Cost Explorer to understand what caused the spike
2. Review your usage patterns in CloudWatch
3. Restart services manually only after investigating the cost increase

To restart:
- EB: eb create or use AWS Console
- Lambda: Re-add Alexa trigger permission

This is an automated safety measure to prevent runaway costs.
                """
                
                sns_topic_arn = f'arn:aws:sns:us-east-1:{account_id}:aws-billing-alerts'
                sns_client.publish(
                    TopicArn=sns_topic_arn,
                    Subject='🚨 AWS Services Automatically Stopped - Budget Exceeded',
                    Message=message
                )
                logger.info("✅ Emergency notification sent")
            except Exception as e:
                logger.error(f"❌ Failed to send notification: {str(e)}")
        else:
            logger.info("No services were stopped, skipping notification")
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Budget cutoff executed successfully',
                'services_stopped': services_stopped
            })
        }
        
    except Exception as e:
        logger.error(f"❌ Budget cutoff failed: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e)
            })
        }
