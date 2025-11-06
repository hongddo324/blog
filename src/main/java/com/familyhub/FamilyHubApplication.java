package com.familyhub;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

/**
 * FamilyHub Application
 * 가족을 위한 통합 허브 서비스
 *
 * @author FamilyHub Team
 * @version 1.0
 */
@SpringBootApplication
@EnableJpaAuditing
public class FamilyHubApplication {

    public static void main(String[] args) {
        SpringApplication.run(FamilyHubApplication.class, args);
    }

}
