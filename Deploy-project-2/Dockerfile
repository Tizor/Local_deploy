FROM eclipse-temurin:17-jdk-alpine

WORKDIR /app

# Копируем jar из папки services/project2-hello
COPY build/libs/*.jar app.jar

EXPOSE 8082

ENTRYPOINT ["java", "-jar", "app.jar"]