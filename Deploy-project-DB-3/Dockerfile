FROM eclipse-temurin:21-jdk-alpine

WORKDIR /app

# Копируем jar из папки services/project3-db
COPY build/libs/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]