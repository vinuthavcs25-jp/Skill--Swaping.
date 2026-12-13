# Build the Spring Boot application with Java 17.
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY pom.xml .
COPY src ./src
RUN mvn -B -DskipTests clean package

# Use Ubuntu-based JRE because the startup check uses Bash TCP support.
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends bash ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /workspace/target/skillswap-1.0.0.jar /app/app.jar
EXPOSE 8080
# Wait for the private MySQL service before Spring/Hibernate initializes.
ENTRYPOINT ["bash", "-lc", "set -e; if [ -n \"${DB_HOST:-}\" ]; then DB_PORT=\"${DB_PORT:-3306}\"; echo \"Waiting for MySQL at ${DB_HOST}:${DB_PORT}...\"; ready=0; for attempt in $(seq 1 180); do if (echo > /dev/tcp/${DB_HOST}/${DB_PORT}) >/dev/null 2>&1; then ready=1; break; fi; sleep 3; done; if [ \"$ready\" -ne 1 ]; then echo \"ERROR: MySQL did not become reachable at ${DB_HOST}:${DB_PORT}. Check the Render database service and private network.\"; exit 1; fi; echo 'MySQL TCP port is reachable.'; sleep 5; fi; exec java -jar /app/app.jar"]
