FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/skillswap-1.0.0.jar app.jar
EXPOSE 8080
# Wait for MySQL to accept TCP connections before starting Spring Boot.
# The delay gives MySQL time to finish initialization after opening its port.
ENTRYPOINT ["bash", "-lc", "for i in {1..90}; do if (echo > /dev/tcp/${DB_HOST:-skillswap-mysql}/${DB_PORT:-3306}) >/dev/null 2>&1; then echo 'MySQL TCP port is reachable'; sleep 10; exec java -jar /app/app.jar; fi; echo 'Waiting for MySQL...'; sleep 3; done; echo 'MySQL did not become reachable within 270 seconds'; exit 1"]
