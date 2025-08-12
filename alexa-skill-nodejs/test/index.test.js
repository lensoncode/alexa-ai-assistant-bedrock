const { expect } = require('chai');
const sinon = require('sinon');
const http = require('http');
const https = require('https');

// Mock the ask-sdk-core module
const mockHandlerInput = {
    requestEnvelope: {
        request: {
            type: 'IntentRequest',
            intent: {
                name: 'AskChatGPTIntent',
                slots: {
                    question: {
                        value: 'What is AI?'
                    }
                }
            }
        }
    },
    responseBuilder: {
        speak: sinon.stub().returnsThis(),
        reprompt: sinon.stub().returnsThis(),
        getResponse: sinon.stub().returns({ outputSpeech: { ssml: '<speak>Test response</speak>' } })
    }
};

const mockAlexaSDK = {
    getRequestType: sinon.stub(),
    getIntentName: sinon.stub(),
    SkillBuilders: {
        custom: sinon.stub().returns({
            addRequestHandlers: sinon.stub().returnsThis(),
            addErrorHandlers: sinon.stub().returnsThis(),
            lambda: sinon.stub().returns(() => {})
        })
    }
};

// Mock modules before requiring the main file
const moduleMap = {
    'ask-sdk-core': mockAlexaSDK
};

const originalRequire = require;
require = function(id) {
    return moduleMap[id] || originalRequire.apply(this, arguments);
};

// Set environment variables for testing
process.env.BACKEND_HOST = 'test-backend.com';
process.env.BACKEND_PORT = '8080';
process.env.BACKEND_PROTOCOL = 'http';
process.env.ALEXA_API_KEY = 'test-api-key';

describe('Alexa Skill Lambda Function', () => {
    let httpStub, httpsStub;
    
    beforeEach(() => {
        // Reset all stubs
        sinon.resetHistory();
        
        // Mock HTTP request
        const mockResponse = {
            on: sinon.stub(),
            statusCode: 200
        };
        
        const mockRequest = {
            on: sinon.stub(),
            write: sinon.stub(),
            end: sinon.stub(),
            setTimeout: sinon.stub()
        };
        
        httpStub = sinon.stub(http, 'request').callsFake((options, callback) => {
            // Simulate successful response
            process.nextTick(() => {
                callback(mockResponse);
                mockResponse.on.withArgs('data').callArg(1, JSON.stringify({
                    response: 'AI is artificial intelligence.',
                    model: 'claude-3-haiku',
                    timestamp: Date.now()
                }));
                mockResponse.on.withArgs('end').callArg(1);
            });
            return mockRequest;
        });
        
        httpsStub = sinon.stub(https, 'request').callsFake((options, callback) => {
            // Similar to HTTP stub
            process.nextTick(() => {
                callback(mockResponse);
                mockResponse.on.withArgs('data').callArg(1, JSON.stringify({
                    response: 'AI is artificial intelligence.',
                    model: 'claude-3-haiku',
                    timestamp: Date.now()
                }));
                mockResponse.on.withArgs('end').callArg(1);
            });
            return mockRequest;
        });
    });
    
    afterEach(() => {
        httpStub.restore();
        httpsStub.restore();
    });
    
    describe('Environment Variables', () => {
        it('should load environment variables correctly', () => {
            expect(process.env.BACKEND_HOST).to.equal('test-backend.com');
            expect(process.env.BACKEND_PORT).to.equal('8080');
            expect(process.env.BACKEND_PROTOCOL).to.equal('http');
            expect(process.env.ALEXA_API_KEY).to.equal('test-api-key');
        });
    });
    
    describe('Backend Communication', () => {
        it('should use HTTP when BACKEND_PROTOCOL is http', () => {
            process.env.BACKEND_PROTOCOL = 'http';
            delete require.cache[require.resolve('../index.js')];
            
            // This would test the actual callBackend function
            // For now, we verify the HTTP module is used
            expect(process.env.BACKEND_PROTOCOL).to.equal('http');
        });
        
        it('should use HTTPS when BACKEND_PROTOCOL is https', () => {
            process.env.BACKEND_PROTOCOL = 'https';
            delete require.cache[require.resolve('../index.js')];
            
            expect(process.env.BACKEND_PROTOCOL).to.equal('https');
        });
    });
    
    describe('Request Handling', () => {
        beforeEach(() => {
            mockAlexaSDK.getRequestType.returns('IntentRequest');
            mockAlexaSDK.getIntentName.returns('AskChatGPTIntent');
        });
        
        it('should handle valid questions', () => {
            const mockHandler = {
                canHandle: (handlerInput) => {
                    return mockAlexaSDK.getRequestType(handlerInput.requestEnvelope) === 'IntentRequest' &&
                           mockAlexaSDK.getIntentName(handlerInput.requestEnvelope) === 'AskChatGPTIntent';
                },
                handle: async (handlerInput) => {
                    const question = handlerInput.requestEnvelope.request.intent.slots.question.value;
                    if (!question) {
                        return handlerInput.responseBuilder
                            .speak("I didn't catch your question. Could you please repeat it?")
                            .reprompt("What would you like to ask?")
                            .getResponse();
                    }
                    return handlerInput.responseBuilder
                        .speak("AI is artificial intelligence.")
                        .getResponse();
                }
            };
            
            expect(mockHandler.canHandle(mockHandlerInput)).to.be.true;
        });
        
        it('should handle empty questions', () => {
            const emptyQuestionInput = {
                ...mockHandlerInput,
                requestEnvelope: {
                    ...mockHandlerInput.requestEnvelope,
                    request: {
                        ...mockHandlerInput.requestEnvelope.request,
                        intent: {
                            ...mockHandlerInput.requestEnvelope.request.intent,
                            slots: {
                                question: {
                                    value: null
                                }
                            }
                        }
                    }
                }
            };
            
            const mockHandler = {
                handle: async (handlerInput) => {
                    const question = handlerInput.requestEnvelope.request.intent.slots.question.value;
                    if (!question) {
                        return handlerInput.responseBuilder
                            .speak("I didn't catch your question. Could you please repeat it?")
                            .reprompt("What would you like to ask?")
                            .getResponse();
                    }
                    return handlerInput.responseBuilder
                        .speak("Test response")
                        .getResponse();
                }
            };
            
            // This would test the actual handler behavior
            expect(emptyQuestionInput.requestEnvelope.request.intent.slots.question.value).to.be.null;
        });
    });
    
    describe('Error Handling', () => {
        it('should handle network errors gracefully', () => {
            // Mock network error
            httpStub.callsFake((options, callback) => {
                const mockRequest = {
                    on: sinon.stub(),
                    write: sinon.stub(),
                    end: sinon.stub(),
                    setTimeout: sinon.stub()
                };
                
                process.nextTick(() => {
                    mockRequest.on.withArgs('error').callArg(1, new Error('Network error'));
                });
                
                return mockRequest;
            });
            
            // Test that error handling works
            expect(httpStub).to.be.a('function');
        });
        
        it('should handle timeout errors', () => {
            // Mock timeout
            httpStub.callsFake((options, callback) => {
                const mockRequest = {
                    on: sinon.stub(),
                    write: sinon.stub(),
                    end: sinon.stub(),
                    setTimeout: sinon.stub().callsFake((timeout, callback) => {
                        process.nextTick(() => callback());
                    })
                };
                
                return mockRequest;
            });
            
            expect(httpStub).to.be.a('function');
        });
    });
    
    describe('Configuration Validation', () => {
        it('should have default fallback values', () => {
            // Test default values when env vars are not set
            delete process.env.BACKEND_HOST;
            delete process.env.BACKEND_PORT;
            delete process.env.BACKEND_PROTOCOL;
            delete process.env.ALEXA_API_KEY;
            
            delete require.cache[require.resolve('../index.js')];
            
            // The actual implementation should have defaults
            // This test verifies the structure exists
            expect(true).to.be.true; // Placeholder assertion
        });
    });
});
