package com.example.springboot_ai_driven_template;

import org.springframework.boot.SpringApplication;

public class TestSpringbootAiDrivenTemplateApplication {

	public static void main(String[] args) {
		SpringApplication.from(SpringbootAiDrivenTemplateApplication::main).with(TestcontainersConfiguration.class).run(args);
	}

}
