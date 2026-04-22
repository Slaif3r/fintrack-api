# ── Dev container — Fintrack Expense Tracker ──────────────────────────────────
# Base image ships with: Java 21 (Temurin), Maven 3.9
# Works on linux/amd64 AND linux/arm64 (MacBook M-series, Codespaces)
# ──────────────────────────────────────────────────────────────────────────────
FROM mcr.microsoft.com/devcontainers/java:21-bookworm

ENV DEBIAN_FRONTEND=noninteractive

# Remove Yarn apt source lists if present (prevents NO_PUBKEY failures)
RUN rm -f /etc/apt/sources.list.d/yarn.list \
          /etc/apt/sources.list.d/yarn*.list \
          /etc/apt/sources.list.d/*yarn* || true

# ── System packages ───────────────────────────────────────────────────────────
# Each group maps to an extension or tool in the stack:
#   postgresql-client  → SQLTools can run psql commands directly
#   httpie             → REST Client alternative for quick CLI testing
#   jq                 → Parse JSON responses in terminal
#   git / openssh      → GitLens + GitHub operations
#   build-essential    → Needed by some Maven native plugins
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    wget \
    curl \
    git \
    openssh-client \
    procps \
    build-essential \
    ca-certificates \
    # Database CLI — used by SQLTools and manual DB inspection
    postgresql-client \
    # JSON pretty-printer — useful when testing API responses in the terminal
    jq \
    # HTTP client — quick API testing from the terminal
    httpie \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# Codespaces standard workspace path
WORKDIR /workspaces/expense-tracker

# Pre-download Maven dependencies — cached until pom.xml changes
# Makes the first 'mvn spring-boot:run' inside Codespaces much faster
COPY --chown=vscode pom.xml .
RUN mvn dependency:go-offline -q || true

# Java env — mirrors PYTHONUNBUFFERED pattern from the Python project
ENV MAVEN_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75" \
    JAVA_TOOL_OPTIONS="-Dfile.encoding=UTF-8"
