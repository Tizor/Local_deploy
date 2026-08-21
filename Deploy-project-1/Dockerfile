# Базовый образ
FROM eclipse-temurin:17-jdk-alpine

# Устанавливаем рабочую директорию
WORKDIR /app

# Копируем собранный jar файл из папки services/project1-hello
# Важно: контекст сборки должен быть корнем проекта!
COPY build/libs/*.jar app.jar

# Открываем порт
EXPOSE 8081

# Запускаем приложение
ENTRYPOINT ["java", "-jar", "app.jar"]