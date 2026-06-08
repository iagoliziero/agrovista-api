# --- Stage 1: Build ---
FROM gradle:8.14-jdk21 AS build

LABEL maintainer="rm564063"
LABEL version="1.0"
LABEL description="Agrovista - API REST Spring Boot + H2"

WORKDIR /app

COPY . .

RUN gradle clean build -x test --no-daemon

# --- Stage 2: Runtime ---
FROM eclipse-temurin:21-jre-jammy

LABEL application="api-agrovista-rm564063"

WORKDIR /app

COPY --from=build /app/build/libs/*.jar app.jar

EXPOSE 8080

ENV SPRING_PROFILES_ACTIVE=prod

RUN useradd -ms /bin/bash agrovista

USER agrovista

ENTRYPOINT ["java", "-jar", "app.jar"]

