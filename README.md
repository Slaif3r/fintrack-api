# Fintrack API

[![Java Version](https://img.shields.io/badge/java-21-blue)](https://openjdk.org/projects/jdk/21/)
[![Spring Boot](https://img.shields.io/badge/spring%20boot-3.3-brightgreen)](https://spring.io/projects/spring-boot)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Build](https://img.shields.io/badge/build-passing-brightgreen)]()
[![Deploy](https://img.shields.io/badge/deploy-Railway-purple)](https://railway.app)

REST API for personal finance management — accounts, transactions, and budgets.

## License

This project is licensed under the MIT License.

## Notice

This repository is intended for educational and demonstrative purposes.
Commercial usage of the deployed service and business logic may require
explicit permission from the author.
Aristides A. Morcillo .T

## Overview

Fintrack is a backend REST API for personal finance management built with Spring Boot 3.

It provides:

* Account management across multiple financial account types
* Transaction tracking with categorisation, pagination, and filtering
* Budget management with over-budget alerts
* JWT-based authentication and per-user data isolation
* Monthly spending summaries and category-level analytics

## Target Users

* Individuals managing personal finances across multiple accounts
* Developers looking for a reference Spring Boot 3 REST API project
* Clients evaluating backend engineering for fintech use cases

## Core Value

Give individuals a clear, structured view of where their money goes — replacing spreadsheets with a reliable API that can power any frontend or mobile client.

## Stack

| Purpose | Tool |
| --- | --- |
| Language | Java 21 |
| Framework | Spring Boot 3.3 |
| Database | PostgreSQL 16 |
| ORM | Spring Data JPA / Hibernate |
| Migrations | Flyway |
| Security | Spring Security + JWT |
| Mapping | MapStruct |
| Docs | SpringDoc OpenAPI (Swagger UI) |
| Testing | JUnit 5 + Testcontainers |
| Containerisation | Docker + Docker Compose |
| CI/CD | GitHub Actions |
| Deployment | Railway |
| Dev Environment | GitHub Codespaces |

## Getting Started

**Prerequisites:** Java 21, Maven 3.9+, Docker

```bash
# 1. Start the database
docker compose up -d postgres

# 2. Run the API (Flyway migrations run automatically)
./mvnw spring-boot:run

# 3. Open Swagger UI
open http://localhost:8080/swagger-ui.html
```
