package com.fintrack.expensetracker.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

/**
 * Activates Spring Data JPA auditing so that @CreatedDate and
 * @LastModifiedDate on BaseEntity are populated automatically.
 */
@Configuration
@EnableJpaAuditing
public class JpaConfig {
}
