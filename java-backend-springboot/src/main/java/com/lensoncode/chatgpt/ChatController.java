package com.lensoncode.chatgpt;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import software.amazon.awssdk.services.bedrockruntime.BedrockRuntimeClient;
import software.amazon.awssdk.services.bedrockruntime.model.InvokeModelRequest;
import software.amazon.awssdk.services.bedrockruntime.model.InvokeModelResponse;
import software.amazon.awssdk.core.SdkBytes;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.node.ObjectNode;

import java.util.Map;
import java.util.HashMap;
import java.util.logging.Logger;
import java.util.logging.Level;

@RestController
@CrossOrigin(origins = "*")
public class ChatController {
    
    private static final Logger logger = Logger.getLogger(ChatController.class.getName());
    
    @Value("${alexa.api.key:}")
    private String alexaApiKey;
    
    @Value("${aws.bedrock.model.id:anthropic.claude-3-haiku-20240307-v1:0}")
    private String bedrockModelId;
    
    @Autowired
    private BedrockRuntimeClient bedrockClient;
    
    @Autowired
    private ObjectMapper objectMapper;

    @PostMapping("/chat")
    public ResponseEntity<Map<String, Object>> chat(@RequestBody Map<String, String> body,
                                                   @RequestHeader(value = "x-mcp-token", required = false) String mcpToken,
                                                   @RequestHeader(value = "x-api-key", required = false) String apiKey) {
        try {
            // API Key validation
            if (alexaApiKey != null && !alexaApiKey.isEmpty()) {
                if (apiKey == null || !alexaApiKey.equals(apiKey)) {
                    logger.warning("Invalid or missing API key");
                    return ResponseEntity.status(401)
                        .body(Map.of("error", "Unauthorized - Invalid API key"));
                }
            }
            
            String message = body.get("message");
            if (message == null || message.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                    .body(Map.of("error", "Message is required"));
            }

            logger.info("Received chat request: " + message);
            
            // Call AWS Bedrock Claude model
            String response = invokeBedrockClaude(message);
            
            Map<String, Object> result = new HashMap<>();
            result.put("response", response);
            result.put("model", bedrockModelId);
            result.put("timestamp", System.currentTimeMillis());
            
            if (mcpToken != null) {
                result.put("mcp_token_present", true);
            }
            
            return ResponseEntity.ok(result);
            
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Error processing chat request", e);
            return ResponseEntity.internalServerError()
                .body(Map.of("error", "Internal server error: " + e.getMessage()));
        }
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "healthy", "service", "alexa-chatgpt-backend"));
    }

    private String invokeBedrockClaude(String message) throws Exception {
        // Create the request payload for Claude
        ObjectNode requestBody = objectMapper.createObjectNode();
        requestBody.put("anthropic_version", "bedrock-2023-05-31");
        requestBody.put("max_tokens", 1000);
        requestBody.put("temperature", 0.7);
        
        ObjectNode messageNode = objectMapper.createObjectNode();
        messageNode.put("role", "user");
        messageNode.put("content", message);
        
        requestBody.set("messages", objectMapper.createArrayNode().add(messageNode));
        
        String requestBodyString = objectMapper.writeValueAsString(requestBody);
        
        // Create the Bedrock request
        InvokeModelRequest request = InvokeModelRequest.builder()
            .modelId(bedrockModelId)
            .body(SdkBytes.fromUtf8String(requestBodyString))
            .build();
        
        // Invoke the model
        InvokeModelResponse response = bedrockClient.invokeModel(request);
        String responseBody = response.body().asUtf8String();
        
        // Parse the response
        JsonNode responseJson = objectMapper.readTree(responseBody);
        String content = responseJson.path("content")
            .path(0)
            .path("text")
            .asText();
        
        return content;
    }
}