package com.lensoncode.chatgpt;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import software.amazon.awssdk.services.bedrockruntime.BedrockRuntimeClient;
import software.amazon.awssdk.services.bedrockruntime.model.InvokeModelRequest;
import software.amazon.awssdk.services.bedrockruntime.model.InvokeModelResponse;
import software.amazon.awssdk.core.SdkBytes;

import java.util.Map;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ChatController.class)
@TestPropertySource(properties = {
    "alexa.api.key=test-api-key",
    "aws.bedrock.model.id=anthropic.claude-3-haiku-20240307-v1:0"
})
public class ChatControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private BedrockRuntimeClient bedrockClient;

    @Autowired
    private ObjectMapper objectMapper;

    private String testApiKey = "test-api-key";
    private String validRequestBody;
    private String mockBedrockResponse;

    @BeforeEach
    void setUp() {
        validRequestBody = "{\"message\": \"Hello, what is AI?\"}";
        mockBedrockResponse = "{\"content\": [{\"text\": \"AI is artificial intelligence.\"}]}";
    }

    @Test
    void healthEndpoint_ShouldReturnHealthy() throws Exception {
        mockMvc.perform(get("/health"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("healthy"))
            .andExpect(jsonPath("$.service").value("alexa-chatgpt-backend"));
    }

    @Test
    void chatEndpoint_WithValidRequest_ShouldReturnResponse() throws Exception {
        // Mock Bedrock response
        InvokeModelResponse mockResponse = InvokeModelResponse.builder()
            .body(SdkBytes.fromUtf8String(mockBedrockResponse))
            .build();
        when(bedrockClient.invokeModel(any(InvokeModelRequest.class))).thenReturn(mockResponse);

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .content(validRequestBody))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.response").value("AI is artificial intelligence."))
            .andExpect(jsonPath("$.model").value("anthropic.claude-3-haiku-20240307-v1:0"))
            .andExpect(jsonPath("$.timestamp").exists());
    }

    @Test
    void chatEndpoint_WithInvalidApiKey_ShouldReturnUnauthorized() throws Exception {
        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", "invalid-key")
                .content(validRequestBody))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.error").value("Unauthorized - Invalid API key"));
    }

    @Test
    void chatEndpoint_WithMissingApiKey_ShouldReturnUnauthorized() throws Exception {
        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .content(validRequestBody))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.error").value("Unauthorized - Invalid API key"));
    }

    @Test
    void chatEndpoint_WithEmptyMessage_ShouldReturnBadRequest() throws Exception {
        String emptyMessageBody = "{\"message\": \"\"}";

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .content(emptyMessageBody))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error").value("Message is required"));
    }

    @Test
    void chatEndpoint_WithMissingMessage_ShouldReturnBadRequest() throws Exception {
        String noMessageBody = "{}";

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .content(noMessageBody))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error").value("Message is required"));
    }

    @Test
    void chatEndpoint_WithMcpToken_ShouldIncludeMcpTokenFlag() throws Exception {
        // Mock Bedrock response
        InvokeModelResponse mockResponse = InvokeModelResponse.builder()
            .body(SdkBytes.fromUtf8String(mockBedrockResponse))
            .build();
        when(bedrockClient.invokeModel(any(InvokeModelRequest.class))).thenReturn(mockResponse);

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .header("x-mcp-token", "test-token")
                .content(validRequestBody))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.mcp_token_present").value(true));
    }

    @Test
    void chatEndpoint_WithBedrockError_ShouldReturnInternalServerError() throws Exception {
        // Mock Bedrock throwing an exception
        when(bedrockClient.invokeModel(any(InvokeModelRequest.class)))
            .thenThrow(new RuntimeException("Bedrock service error"));

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .content(validRequestBody))
            .andExpect(status().isInternalServerError())
            .andExpect(jsonPath("$.error").value("Internal server error: Bedrock service error"));
    }

    @Test
    void chatEndpoint_WithInvalidJson_ShouldReturnBadRequest() throws Exception {
        String invalidJson = "{invalid json}";

        mockMvc.perform(post("/chat")
                .contentType(MediaType.APPLICATION_JSON)
                .header("x-api-key", testApiKey)
                .content(invalidJson))
            .andExpect(status().isBadRequest());
    }
}
