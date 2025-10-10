FROM maven:3.9.11-eclipse-temurin-21 AS builder
WORKDIR /app
ARG GITHUB_USERNAME
ARG GITHUB_PASSWORD

# Get and cache dependecies
COPY pom.xml .
COPY mvnw .
COPY settings.xml .
COPY .mvn .mvn
RUN ./mvnw -U dependency:go-offline -B \
    --settings settings.xml \
    -Dgithub.username=${GITHUB_USERNAME} \
    -Dgithub.password=${GITHUB_PASSWORD}

COPY src src
RUN ./mvnw clean package -U \
    --settings settings.xml \
    -Dgithub.username=${GITHUB_USERNAME} \
    -Dgithub.password=${GITHUB_PASSWORD}

FROM eclipse-temurin:21-jre-alpine AS runner
WORKDIR /app
COPY --from=builder /app/target/*.jar spring-service-identity.jar
EXPOSE 8181
ENTRYPOINT exec java -jar spring-service-identity.jar