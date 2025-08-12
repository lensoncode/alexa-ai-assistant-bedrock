const Alexa = require('ask-sdk-core');
const https = require('https');
const http = require('http');

// Configuration - these should be set as environment variables in production
const BACKEND_HOST = process.env.BACKEND_HOST || 'localhost';
const BACKEND_PORT = process.env.BACKEND_PORT || '8080';
const BACKEND_PROTOCOL = process.env.BACKEND_PROTOCOL || 'http';
const ALEXA_API_KEY = process.env.ALEXA_API_KEY || '';

const AskChatGPTIntentHandler = {
    canHandle(handlerInput) {
        return Alexa.getRequestType(handlerInput.requestEnvelope) === 'IntentRequest'
            && Alexa.getIntentName(handlerInput.requestEnvelope) === 'AskChatGPTIntent';
    },
    async handle(handlerInput) {
        const question = handlerInput.requestEnvelope.request.intent.slots.question.value;
        
        if (!question) {
            return handlerInput.responseBuilder
                .speak("I didn't catch your question. Could you please repeat it?")
                .reprompt("What would you like to ask?")
                .getResponse();
        }

        try {
            const responseText = await callBackend(question);
            return handlerInput.responseBuilder
                .speak(responseText)
                .getResponse();
        } catch (error) {
            console.error('Error calling backend:', error);
            return handlerInput.responseBuilder
                .speak("I'm sorry, I'm having trouble connecting to my brain right now. Please try again later.")
                .getResponse();
        }
    }
};

const LaunchRequestHandler = {
    canHandle(handlerInput) {
        return Alexa.getRequestType(handlerInput.requestEnvelope) === 'LaunchRequest';
    },
    handle(handlerInput) {
        const speechText = "Hello! I'm your AI assistant powered by Claude. You can ask me anything by saying 'Ask ChatGPT' followed by your question.";
        
        return handlerInput.responseBuilder
            .speak(speechText)
            .reprompt("What would you like to know?")
            .getResponse();
    }
};

const HelpIntentHandler = {
    canHandle(handlerInput) {
        return Alexa.getRequestType(handlerInput.requestEnvelope) === 'IntentRequest'
            && Alexa.getIntentName(handlerInput.requestEnvelope) === 'AMAZON.HelpIntent';
    },
    handle(handlerInput) {
        const speechText = "You can ask me questions by saying 'Ask ChatGPT' followed by your question. For example, 'Ask ChatGPT what is artificial intelligence?'";
        
        return handlerInput.responseBuilder
            .speak(speechText)
            .reprompt("Try asking me something!")
            .getResponse();
    }
};

const CancelAndStopIntentHandler = {
    canHandle(handlerInput) {
        return Alexa.getRequestType(handlerInput.requestEnvelope) === 'IntentRequest'
            && (Alexa.getIntentName(handlerInput.requestEnvelope) === 'AMAZON.CancelIntent'
                || Alexa.getIntentName(handlerInput.requestEnvelope) === 'AMAZON.StopIntent');
    },
    handle(handlerInput) {
        const speechText = "Goodbye!";
        
        return handlerInput.responseBuilder
            .speak(speechText)
            .getResponse();
    }
};

const SessionEndedRequestHandler = {
    canHandle(handlerInput) {
        return Alexa.getRequestType(handlerInput.requestEnvelope) === 'SessionEndedRequest';
    },
    handle(handlerInput) {
        console.log(`Session ended with reason: ${handlerInput.requestEnvelope.request.reason}`);
        return handlerInput.responseBuilder.getResponse();
    }
};

const ErrorHandler = {
    canHandle() {
        return true;
    },
    handle(handlerInput, error) {
        console.log(`Error handled: ${error.stack}`);
        
        return handlerInput.responseBuilder
            .speak("Sorry, I encountered an error. Please try again.")
            .reprompt("What would you like to ask?")
            .getResponse();
    }
};

function callBackend(question) {
    return new Promise((resolve, reject) => {
        const data = JSON.stringify({ message: question });
        const options = {
            hostname: BACKEND_HOST,
            port: BACKEND_PORT,
            path: '/chat',
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Content-Length': Buffer.byteLength(data),
                'x-api-key': ALEXA_API_KEY
            },
            timeout: 10000 // 10 second timeout
        };

        const requestModule = BACKEND_PROTOCOL === 'https' ? https : http;
        const req = requestModule.request(options, (res) => {
            let body = '';
            
            res.on('data', (chunk) => {
                body += chunk;
            });
            
            res.on('end', () => {
                try {
                    if (res.statusCode === 200) {
                        const response = JSON.parse(body);
                        resolve(response.response || "I received a response but it was empty.");
                    } else {
                        console.error(`Backend returned status ${res.statusCode}: ${body}`);
                        reject(new Error(`Backend error: ${res.statusCode}`));
                    }
                } catch (error) {
                    console.error('Error parsing backend response:', error);
                    reject(new Error('Invalid response from backend'));
                }
            });
        });

        req.on('error', (error) => {
            console.error('Request error:', error);
            reject(error);
        });

        req.on('timeout', () => {
            req.destroy();
            reject(new Error('Request timeout'));
        });

        req.write(data);
        req.end();
    });
}

exports.handler = Alexa.SkillBuilders.custom()
    .addRequestHandlers(
        LaunchRequestHandler,
        AskChatGPTIntentHandler,
        HelpIntentHandler,
        CancelAndStopIntentHandler,
        SessionEndedRequestHandler
    )
    .addErrorHandlers(ErrorHandler)
    .lambda();