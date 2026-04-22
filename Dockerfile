# ── Production Dockerfile — Fintrack Expense Tracker ──────────────────────────
#
# Multi-stage build:
#   Stage 1 (builder) — Maven + JDK 21 compiles and packages the fat JAR
#   Stage 2 (runtime) — Eclipse Temurin JRE 21 slim runs it
#
# Multi-platform:
#   Buildable for linux/amd64 (x86 servers, Railway, Render) AND
#   linux/arm64 (MacBook M-series local testing, AWS Graviton).
#
#   Build both platforms:
#     docker buildx build --platform linux/amd64,linux/arm64 -t fintrack-api .
#
# ──────────────────────────────────────────────────────────────────────────────

# ── Stage 1: Build ────────────────────────────────────────────────────────────
FROM eclipse-temurin:21-jdk-bookworm AS builder

ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /build

# Copy dependency manifest first — Docker caches this layer until pom.xml changes
COPY pom.xml .
COPY .mvn/ .mvn/
COPY mvnw .

RUN chmod +x mvnw \
 && ./mvnw dependency:go-offline -q

# Copy source and build — skips tests (run those in CI, not in the image build)
COPY src/ src/
RUN ./mvnw package -DskipTests -q

# ── Stage 2: Runtime ──────────────────────────────────────────────────────────
FROM eclipse-temurin:21-jre-bookworm AS runtime

ENV DEBIAN_FRONTEND=noninteractive

# Minimal runtime packages only
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# Non-root user — security best practice for production containers
RUN groupadd --system fintrack \
 && useradd --system --gid fintrack --shell /bin/false fintrack

WORKDIR /app

# Copy the fat JAR from the builder stage
COPY --from=builder --chown=fintrack:fintrack /build/target/*.jar app.jar

USER fintrack

# Health check — used by Railway / Render / Docker Compose to monitor the container
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8080/actuator/health || exit 1

EXPOSE 8080

# UseContainerSupport lets the JVM read Docker cgroup memory limits.
# MaxRAMPercentage=75 means the JVM heap uses up to 75% of the container's RAM
# — critical to avoid OOMKills on constrained free-tier instances.
ENTRYPOINT ["java", \
    "-XX:+UseContainerSupport", \
    "-XX:MaxRAMPercentage=75.0", \
    "-Djava.security.egd=file:/dev/./urandom", \
    "-jar", "app.jar"]
