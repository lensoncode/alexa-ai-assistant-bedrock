package com.lensoncode.chatgpt;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.TestPropertySource;
import software.amazon.awssdk.services.bedrockruntime.BedrockRuntimeClient;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@TestPropertySource(properties = {
    "aws.region=us-east-1",
    "alexa.api.key=test-key",
    "aws.bedrock.model.id=test-model-id"
})
public class ApplicationTest {

    @Autowired
    private BedrockRuntimeClient bedrockClient;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void contextLoads() {
        // Test that Spring context loads successfully
        assertThat(bedrockClient).isNotNull();
        assertThat(objectMapper).isNotNull();
    }

    @Test
    void bedrockClientBean_ShouldBeConfigured() {
        // Test that BedrockRuntimeClient bean is properly configured
        assertThat(bedrockClient).isNotNull();
        assertThat(bedrockClient.serviceName()).isEqualTo("bedrock");
    }

    @Test
    void objectMapperBean_ShouldBeConfigured() {
        // Test that ObjectMapper bean is properly configured
        assertThat(objectMapper).isNotNull();
    }
}
