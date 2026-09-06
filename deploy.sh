#!/bin/bash

# ======================================================
# ОПРЕДЕЛЕНИЕ ДИРЕКТОРИИ СКРИПТА
# ======================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/.petproject_config"
CONFIG_VERSION="3.0"

# ======================================================
# ВСПОМОГАТЕЛЬНАЯ ФУНКЦИЯ
# ======================================================

# Преобразование строки в нижний регистр
to_lowercase() {
    echo "$1" | tr '[:upper:]' '[:lower:]'
}

# ======================================================
# ФУНКЦИИ РАБОТЫ С КОНФИГОМ
# ======================================================

# ======================================================
# ФУНКЦИИ РАБОТЫ С КОНФИГОМ
# ======================================================

# Загрузка конфигурации из файла
# Загрузка конфигурации из файла
load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
        # Устанавливаем профиль по умолчанию, если не задан
        if [[ -z "$SPRING_PROFILE" ]]; then
            SPRING_PROFILE="default"
        fi
        if [[ ${#APP_PATHS[@]} -eq 0 ]] || [[ ${#DOCKER_PATHS[@]} -eq 0 ]]; then
            echo "⚠️ Конфигурация повреждена. Запускаем настройку заново..."
            return 1
        fi
        return 0
    else
        return 1
    fi
}


# Сохранение конфигурации в файл
# Сохранение конфигурации в файл
# Сохранение конфигурации в файл
save_config() {
    cat > "$CONFIG_FILE" << EOF
# PETPROJECT Deployment System Configuration
# Version: $CONFIG_VERSION
# Updated: $(date)
# Script directory: $SCRIPT_DIR

# Количество сервисов
APP_COUNT=${#APP_PATHS[@]}

# Пути к Kotlin-приложениям (массив)
APP_PATHS=(
$(printf '    "%s"\n' "${APP_PATHS[@]}")
)

# Пути к папкам с Dockerfile (массив)
DOCKER_PATHS=(
$(printf '    "%s"\n' "${DOCKER_PATHS[@]}")
)

# Путь к docker-compose.yml
COMPOSE_PATH="$COMPOSE_PATH"

# Spring профиль для копирования конфигов
SPRING_PROFILE="$SPRING_PROFILE"
EOF
    echo "✅ Конфигурация сохранена в $CONFIG_FILE"
}

# ======================================================
# ФУНКЦИЯ СОЗДАНИЯ ДИРЕКТОРИЙ
# ======================================================

create_directories() {
    echo "📁 Создаю необходимые директории в $SCRIPT_DIR..."
    
    # Создаем папки для конфигов и логов
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        
        mkdir -p "$SCRIPT_DIR/configs/$lower_name"
        mkdir -p "$SCRIPT_DIR/logs/$lower_name"
        echo "  ✅ configs/$lower_name"
        echo "  ✅ logs/$lower_name"
    done
    
    echo "✅ Все директории созданы!"
}

# ======================================================
# ФУНКЦИИ НАСТРОЙКИ КОНФИГА
# ======================================================

# ======================================================
# ФУНКЦИИ НАСТРОЙКИ КОНФИГА
# ======================================================

# ======================================================
# ФУНКЦИИ НАСТРОЙКИ КОНФИГА
# ======================================================

create_default_config() {
    echo "📝 Конфигурационный файл не найден. Создаем новый..."
    echo ""
    echo "=========================================="
    echo "  ПЕРВОНАЧАЛЬНАЯ НАСТРОЙКА PETPROJECT"
    echo "=========================================="
    echo ""
    echo "📂 Все файлы будут храниться в: $SCRIPT_DIR"
    echo ""
    
    APP_PATHS=()
    DOCKER_PATHS=()
    
    # ==========================================
    # 1. СПРАШИВАЕМ КОЛИЧЕСТВО СЕРВИСОВ
    # ==========================================
    while true; do
        echo -n "Сколько Kotlin-приложений вы хотите настроить? (1-20): "
        read -r app_count
        
        if [[ -z "$app_count" ]]; then
            app_count=3
            echo "  Использую значение по умолчанию: 3"
            break
        elif [[ "$app_count" =~ ^[0-9]+$ ]] && [[ "$app_count" -ge 1 ]] && [[ "$app_count" -le 20 ]]; then
            break
        else
            echo "❌ Введите число от 1 до 20"
        fi
    done
    
    # ==========================================
    # 2. СПРАШИВАЕМ ПУТИ К ПРОЕКТАМ И DOCKERFILE
    # ==========================================
    echo ""
    for ((i=1; i<=app_count; i++)); do
        echo "--- Сервис #$i ---"
        
        # Путь к Kotlin-проекту (контекст сборки)
        echo -n "  Путь к Kotlin-проекту (контекст сборки, где лежит JAR): "
        read -r app_path
        if [[ -z "$app_path" ]]; then
            app_path="../my-kotlin-app-$i"
            echo "  ⚠️  Использую путь по умолчанию: $app_path"
        fi
        APP_PATHS+=("$app_path")
        
        # Путь к папке с Dockerfile
        echo -n "  Путь к папке с Dockerfile: "
        read -r docker_path
        if [[ -z "$docker_path" ]]; then
            docker_path="../config-project-app-$i/docker"
            echo "  ⚠️  Использую путь по умолчанию: $docker_path"
        fi
        DOCKER_PATHS+=("$docker_path")
        
        echo ""
    done
    
    # ==========================================
    # 3. СПРАШИВАЕМ ПУТЬ К DOCKER-COMPOSE
    # ==========================================
    echo "--- Docker Compose ---"
    echo "ℹ️  Вы управляете docker-compose.yml самостоятельно"
    echo "📂 Рекомендую положить его в: $SCRIPT_DIR/docker-compose.yml"
    echo -n "  Укажите путь к вашему docker-compose.yml (Enter - $SCRIPT_DIR/docker-compose.yml): "
    read -r compose_path
    if [[ -z "$compose_path" ]]; then
        COMPOSE_PATH="$SCRIPT_DIR/docker-compose.yml"
    else
        COMPOSE_PATH="$compose_path"
    fi
    
    # ==========================================
    # 4. СПРАШИВАЕМ SPRING ПРОФИЛЬ
    # ==========================================
    echo ""
    echo "--- Spring Profile ---"
    echo "💡 Укажите профиль для копирования конфигов"
    echo "   Например: dev, prod, test, docker, local"
    echo "   Оставьте пустым для default"
    echo ""
    echo -n "Введите профиль (Enter - default): "
    read -r spring_profile
    
    if [[ -z "$spring_profile" ]]; then
        SPRING_PROFILE="default"
    else
        SPRING_PROFILE="$spring_profile"
    fi
    echo "✅ Профиль: $SPRING_PROFILE"
    
    # ==========================================
    # 5. ПОКАЗЫВАЕМ КОНФИГУРАЦИЮ
    # ==========================================
    echo ""
    echo "=========================================="
    echo "  ТЕКУЩАЯ КОНФИГУРАЦИЯ"
    echo "=========================================="
    show_current_config
    
    echo ""
    echo -n "Сохранить эту конфигурацию? (y/n): "
    read -r confirm
    
    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        save_config
        create_directories
        copy_configs
        echo "✅ Конфигурация сохранена!"
    else
        echo "❌ Конфигурация НЕ сохранена."
        return 1
    fi
    
    echo ""
    echo "💡 ВАЖНО: Убедитесь, что ваш docker-compose.yml содержит ВСЕ сервисы"
    echo "   и использует правильные имена образов (в нижнем регистре)"
    echo ""
    echo "📂 Структура директорий:"
    echo "   $SCRIPT_DIR/"
    echo "   ├── .petproject_config    # Конфигурация скрипта"
    echo "   ├── docker-compose.yml    # Ваш docker-compose файл"
    echo "   ├── configs/              # Внешние конфиги"
    echo "   │   ├── <имя_проекта_1>/"
    echo "   │   │   └── application.yml"
    echo "   │   ├── <имя_проекта_2>/"
    echo "   │   │   └── application.yml"
    echo "   │   └── <имя_проекта_3>/"
    echo "   │       └── application.yml"
    echo "   └── logs/                 # Логи контейнеров"
    echo "       ├── <имя_проекта_1>/"
    echo "       ├── <имя_проекта_2>/"
    echo "       └── <имя_проекта_3>/"
    echo ""
    echo "📌 Текущий Spring профиль: $SPRING_PROFILE"
    echo "   При копировании конфигов будет использован файл:"
    if [[ "$SPRING_PROFILE" != "default" ]]; then
        echo "   - application-$SPRING_PROFILE.yml (если существует)"
        echo "   - или application.yml (если профильный не найден)"
    else
        echo "   - application.yml"
    fi
    echo ""
    
    return 0
}

# Показать текущую конфигурацию
# Показать текущую конфигурацию
# Показать текущую конфигурацию
show_current_config() {
    echo ""
    echo "📊 Количество сервисов: ${#APP_PATHS[@]}"
    echo "📂 Директория скрипта: $SCRIPT_DIR"
    echo "🎯 Spring профиль: ${SPRING_PROFILE:-default}"
    echo ""
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local docker_path="${DOCKER_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        
        echo "  Сервис #$((i+1)): $app_name"
        echo "    📁 Kotlin проект (контекст): ${APP_PATHS[$i]}"
        echo "    🐳 Папка с Dockerfile: ${DOCKER_PATHS[$i]}"
        echo "    📂 Конфиг: $SCRIPT_DIR/configs/$lower_name/"
        echo "    📂 Логи: $SCRIPT_DIR/logs/$lower_name/"
        echo ""
    done
    echo "  📄 Docker Compose: $COMPOSE_PATH"
    echo "  🎯 Spring профиль: ${SPRING_PROFILE:-default}"
    echo ""
    echo "💡 Имена образов в docker-compose.yml должны соответствовать (в нижнем регистре):"
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_name=$(basename "${APP_PATHS[$i]}")
        local lower_name=$(to_lowercase "$app_name")
        echo "    Сервис #$((i+1)): ${lower_name}:latest"
    done
}

# ======================================================
# УПРАВЛЕНИЕ СЕРВИСАМИ
# ======================================================

manage_services() {
    echo ""
    echo "=========================================="
    echo "  УПРАВЛЕНИЕ СЕРВИСАМИ"
    echo "=========================================="
    echo ""
    echo "Текущее количество сервисов: ${#APP_PATHS[@]}"
    echo ""
    echo "Выберите действие:"
    echo "  1. ➕ Добавить новый сервис"
    echo "  2. ➖ Удалить сервис"
    echo "  3. 🔄 Изменить количество сервисов (пересоздать все)"
    echo "  4. ✏️ Изменить пути конкретного сервиса"
    echo "  5. 📋 Показать все сервисы"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-5): "
    read -r service_choice
    
    case $service_choice in
        1) add_service ;;
        2) remove_service ;;
        3) recreate_all_services ;;
        4) edit_service_paths ;;
        5) show_current_config ;;
        0) return ;;
        *) echo "❌ Неверный выбор" ;;
    esac
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# Добавление нового сервиса
# Добавление нового сервиса
add_service() {
    echo ""
    echo "--- ➕ ДОБАВЛЕНИЕ НОВОГО СЕРВИСА ---"
    local new_index=$(( ${#APP_PATHS[@]} + 1 ))
    
    echo "Сервис #$new_index"
    echo ""
    
    # Путь к Kotlin-проекту (контекст сборки)
    echo -n "  Путь к Kotlin-проекту (контекст сборки, где лежит JAR): "
    read -r app_path
    if [[ -z "$app_path" ]]; then
        app_path="../my-kotlin-app-$new_index"
        echo "  ⚠️  Использую путь по умолчанию: $app_path"
    fi
    APP_PATHS+=("$app_path")
    
    # Путь к папке с Dockerfile
    echo -n "  Путь к папке с Dockerfile: "
    read -r docker_path
    if [[ -z "$docker_path" ]]; then
        docker_path="../config-project-app-$new_index/docker"
        echo "  ⚠️  Использую путь по умолчанию: $docker_path"
    fi
    DOCKER_PATHS+=("$docker_path")
    
    # Получаем имя проекта
    local app_name=$(basename "$app_path")
    local lower_name=$(to_lowercase "$app_name")
    
    echo ""
    echo "✅ Сервис #$new_index добавлен в конфигурацию!"
    
    # Создаем папки для нового сервиса
    mkdir -p "$SCRIPT_DIR/configs/$lower_name"
    mkdir -p "$SCRIPT_DIR/logs/$lower_name"
    echo "📁 Созданы папки:"
    echo "   $SCRIPT_DIR/configs/$lower_name"
    echo "   $SCRIPT_DIR/logs/$lower_name"
    
    # Копируем конфиг из проекта (если он есть)
    echo ""
    echo "📋 Копирую конфиг из проекта..."
    
    # Определяем имя файла с профилем
    local profile_suffix=""
    local config_filename="application.yml"
    
    if [[ -n "$SPRING_PROFILE" && "$SPRING_PROFILE" != "default" ]]; then
        profile_suffix="-$SPRING_PROFILE"
    fi
    
    # Список возможных файлов в проекте
    local possible_configs=()
    if [[ -n "$profile_suffix" ]]; then
        possible_configs+=(
            "$app_path/src/main/resources/application$profile_suffix.yml"
            "$app_path/src/main/resources/application$profile_suffix.yaml"
            "$app_path/src/main/resources/application$profile_suffix.properties"
            "$app_path/application$profile_suffix.yml"
            "$app_path/application$profile_suffix.yaml"
            "$app_path/application$profile_suffix.properties"
        )
    fi
    possible_configs+=(
        "$app_path/src/main/resources/application.yml"
        "$app_path/src/main/resources/application.yaml"
        "$app_path/src/main/resources/application.properties"
        "$app_path/application.yml"
        "$app_path/application.yaml"
        "$app_path/application.properties"
    )
    
    local found_config=""
    for possible_path in "${possible_configs[@]}"; do
        if [[ -f "$possible_path" ]]; then
            found_config="$possible_path"
            break
        fi
    done
    
    local target_config="$SCRIPT_DIR/configs/$lower_name/$config_filename"
    
    if [[ -n "$found_config" ]]; then
        # Если найден профильный файл, сохраняем с суффиксом
        if [[ "$found_config" == *"$profile_suffix"* ]] && [[ -n "$profile_suffix" ]]; then
            local base_name=$(basename "$found_config")
            target_config="$SCRIPT_DIR/configs/$lower_name/$base_name"
        fi
        cp "$found_config" "$target_config"
        echo "   ✅ Конфиг скопирован из $found_config"
    else
        echo "   ⚠️ application.yml не найден в проекте"
        echo "   📝 Создаю пример конфига: $target_config"
        cat > "$target_config" << 'EOF'
# Application Configuration
# Измените этот файл и сохраните

server:
  port: 8080

database:
  url: jdbc:postgresql://localhost:5432/mydb
  username: user
  password: password

my:
  property: "default-value"
  enabled: true

logging:
  level:
    root: INFO
EOF
    fi
    
    save_config
    
    echo ""
    echo "⚠️  ВАЖНО: Добавьте новый сервис в ваш docker-compose.yml вручную!"
    echo ""
    echo "   Пример для docker-compose.yml:"
    echo "  ─────────────────────────────────────────────"
    echo "  $lower_name:"
    echo "    image: ${lower_name}:latest"
    echo "    container_name: petproject-$lower_name"
    echo "    ports:"
    echo "      - \"$((8080+new_index)):8080\""
    echo "    volumes:"
    echo "      - ./configs/$lower_name/application.yml:/app/config/application.yml:ro"
    echo "      - ./logs/$lower_name:/app/logs"
    echo "    environment:"
    echo "      - SPRING_CONFIG_LOCATION=/app/config/application.yml"
    echo "  ─────────────────────────────────────────────"
    echo ""
}

# Удаление сервиса
remove_service() {
    echo ""
    echo "--- ➖ УДАЛЕНИЕ СЕРВИСА ---"
    
    if [[ ${#APP_PATHS[@]} -eq 0 ]]; then
        echo "❌ Нет сервисов для удаления"
        return
    fi
    
    show_current_config
    echo ""
    echo -n "Введите номер сервиса для удаления (1-${#APP_PATHS[@]}): "
    read -r index
    
    if [[ ! "$index" =~ ^[0-9]+$ ]] || [[ "$index" -lt 1 ]] || [[ "$index" -gt ${#APP_PATHS[@]} ]]; then
        echo "❌ Неверный номер"
        return
    fi
    
    local idx=$((index-1))
    local app_path="${APP_PATHS[$idx]}"
    local app_name=$(basename "$app_path")
    local lower_name=$(to_lowercase "$app_name")
    
    echo ""
    echo "⚠️  Удаляем сервис #$index: $app_name"
    echo -n "Подтвердите (y/n): "
    read -r confirm
    
    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        # Останавливаем контейнер, если он запущен
        local container_name="petproject-$lower_name"
        if docker ps --format '{{.Names}}' | grep -q "^$container_name$"; then
            echo "🔄 Останавливаю контейнер $container_name..."
            docker stop "$container_name" 2>/dev/null
            docker rm "$container_name" 2>/dev/null
        fi
        
        # Опционально: удаляем папки с конфигами и логами
        echo -n "🗑️ Удалить папки configs/$lower_name и logs/$lower_name? (y/n): "
        read -r remove_dirs
        
        if [[ "$remove_dirs" == "y" || "$remove_dirs" == "Y" ]]; then
            rm -rf "$SCRIPT_DIR/configs/$lower_name"
            rm -rf "$SCRIPT_DIR/logs/$lower_name"
            echo "   ✅ Папки удалены"
        fi
        
        unset 'APP_PATHS[$idx]'
        # Переиндексируем массив
        APP_PATHS=("${APP_PATHS[@]}")
        
        save_config
        
        echo ""
        echo "✅ Сервис #$index удален из конфигурации!"
        echo "⚠️  Не забудьте удалить сервис из вашего docker-compose.yml вручную!"
    else
        echo "❌ Удаление отменено"
    fi
}

# Пересоздать все сервисы заново
recreate_all_services() {
    echo ""
    echo "--- 🔄 ИЗМЕНЕНИЕ КОЛИЧЕСТВА СЕРВИСОВ ---"
    echo "Текущее количество: ${#APP_PATHS[@]}"
    echo ""
    
    while true; do
        echo -n "Новое количество сервисов (1-20): "
        read -r new_count
        
        if [[ -z "$new_count" ]]; then
            echo "❌ Введите число"
            continue
        elif [[ "$new_count" =~ ^[0-9]+$ ]] && [[ "$new_count" -ge 1 ]] && [[ "$new_count" -le 20 ]]; then
            break
        else
            echo "❌ Введите число от 1 до 20"
        fi
    done
    
    echo ""
    echo "⚠️  Это пересоздаст ВСЕ сервисы в конфигурации. Текущие настройки будут потеряны."
    echo -n "Продолжить? (y/n): "
    read -r confirm
    
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "❌ Операция отменена"
        return
    fi
    
    # Очищаем массивы
    APP_PATHS=()
    
    echo ""
    for ((i=1; i<=new_count; i++)); do
        echo "--- Сервис #$i ---"
        echo -n "  Путь к Kotlin-проекту (Enter - ../my-kotlin-app-$i): "
        read -r app_path
        APP_PATHS+=("${app_path:-../my-kotlin-app-$i}")
        echo ""
    done
    
    save_config
    create_directories
    copy_configs
    
    echo ""
    echo "✅ Все сервисы пересозданы в конфигурации!"
    echo "⚠️  ВАЖНО: Обновите ваш docker-compose.yml вручную под новое количество сервисов!"
    echo ""
    echo "💡 Пример имен образов для docker-compose.yml (в нижнем регистре):"
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_name=$(basename "${APP_PATHS[$i]}")
        local lower_name=$(to_lowercase "$app_name")
        echo "    Сервис #$((i+1)): ${lower_name}:latest"
    done
}

# Изменить пути конкретного сервиса
edit_service_paths() {
    echo ""
    echo "--- ✏️ ИЗМЕНЕНИЕ ПУТЕЙ СЕРВИСА ---"
    
    if [[ ${#APP_PATHS[@]} -eq 0 ]]; then
        echo "❌ Нет сервисов для изменения"
        return
    fi
    
    show_current_config
    echo ""
    echo -n "Введите номер сервиса для изменения (1-${#APP_PATHS[@]}): "
    read -r index
    
    if [[ ! "$index" =~ ^[0-9]+$ ]] || [[ "$index" -lt 1 ]] || [[ "$index" -gt ${#APP_PATHS[@]} ]]; then
        echo "❌ Неверный номер"
        return
    fi
    
    local idx=$((index-1))
    local old_app_path="${APP_PATHS[$idx]}"
    local old_name=$(basename "$old_app_path")
    local old_lower=$(to_lowercase "$old_name")
    
    echo ""
    echo "Текущие пути для сервиса #$index:"
    echo "  📁 Kotlin проект: $old_app_path"
    echo "  📂 Конфиг: $SCRIPT_DIR/configs/$old_lower/application.yaml"
    echo "  📂 Логи: $SCRIPT_DIR/logs/$old_lower/"
    echo ""
    
    echo -n "Новый путь к Kotlin-проекту (Enter - оставить без изменений): "
    read -r new_app_path
    
    if [[ -n "$new_app_path" ]]; then
        # Обновляем путь
        APP_PATHS[$idx]="$new_app_path"
        
        # Получаем новое имя
        local new_name=$(basename "$new_app_path")
        local new_lower=$(to_lowercase "$new_name")
        
        # Если имя изменилось, переименовываем папки
        if [[ "$old_lower" != "$new_lower" ]]; then
            echo "📁 Переименовываю папки: $old_lower → $new_lower"
            
            if [[ -d "$SCRIPT_DIR/configs/$old_lower" ]]; then
                mv "$SCRIPT_DIR/configs/$old_lower" "$SCRIPT_DIR/configs/$new_lower"
                echo "   ✅ configs/$old_lower → configs/$new_lower"
            fi
            
            if [[ -d "$SCRIPT_DIR/logs/$old_lower" ]]; then
                mv "$SCRIPT_DIR/logs/$old_lower" "$SCRIPT_DIR/logs/$new_lower"
                echo "   ✅ logs/$old_lower → logs/$new_lower"
            fi
        fi
        
        # Копируем конфиг из нового проекта
        copy_configs
        
        save_config
        echo "✅ Пути для сервиса #$index обновлены!"
    else
        echo "❌ Путь не изменен"
    fi
}

# ======================================================
# ОСНОВНЫЕ ФУНКЦИИ
# ======================================================

print_header() {
    echo ""
    echo "=========================================="
    echo "$1"
    echo "=========================================="
}

build_jars() {
    print_header "ШАГ 1: Сборка JAR-архивов через Gradle"
    local success=0
    local failed=0
    
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local service_num=$((i+1))
        
        echo "📦 Собираю сервис #$service_num: $app_path"
        
        if [[ ! -d "$app_path" ]]; then
            echo "❌ Ошибка: папка $app_path не найдена!"
            ((failed++))
            continue
        fi
        
        cd "$app_path" || continue
        
        if [[ -f "./gradlew" ]]; then
            ./gradlew clean build -x test
            if [[ $? -eq 0 ]]; then
                echo "✅ JAR собран для сервиса #$service_num"
                ((success++))
            else
                echo "❌ Ошибка сборки для сервиса #$service_num"
                ((failed++))
            fi
        else
            echo "⚠️ gradlew не найден в $app_path"
            ((failed++))
        fi
        
        cd - > /dev/null || continue
        echo ""
    done
    
    echo "📊 Итог: $success успешно, $failed с ошибками"
}

build_images() {
    print_header "ШАГ 2: Сборка Docker-образов"
    local success=0
    local failed=0
    
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local docker_path="${DOCKER_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        local service_num=$((i+1))
        
        echo "🐳 Собираю образ для сервиса #$service_num: $lower_name"
        echo "   Контекст сборки: $app_path"
        echo "   Dockerfile: $docker_path/Dockerfile"
        
        # Проверки
        if [[ -z "$app_path" ]]; then
            echo "❌ Ошибка: путь к проекту пустой!"
            ((failed++))
            continue
        fi
        
        if [[ ! -d "$app_path" ]]; then
            echo "❌ Ошибка: папка проекта $app_path не найдена!"
            ((failed++))
            continue
        fi
        
        if [[ ! -f "$docker_path/Dockerfile" ]]; then
            echo "❌ Ошибка: Dockerfile не найден в $docker_path"
            ((failed++))
            continue
        fi

                # Удаляем старый образ, если он существует
        if docker images --format '{{.Repository}}:{{.Tag}}' | grep -q "^${lower_name}:latest$"; then
            echo "   🗑️ Удаляю старый образ ${lower_name}:latest..."
            docker rmi "${lower_name}:latest" 2>/dev/null
            if [[ $? -eq 0 ]]; then
                echo "   ✅ Старый образ удален"
            else
                echo "   ⚠️ Не удалось удалить старый образ (возможно, используется контейнером)"
            fi
        fi
        
        echo ""
        echo "▶️  Выполняю: docker build -t ${lower_name}:latest -f $docker_path/Dockerfile \"$app_path\""
        echo ""
        
        docker build -t "${lower_name}:latest" -f "$docker_path/Dockerfile" "$app_path"
        
        if [[ $? -eq 0 ]]; then
            echo "✅ Образ ${lower_name}:latest собран"
            ((success++))
        else
            echo "❌ Ошибка сборки образа для $lower_name"
            ((failed++))
        fi
        
        echo ""
    done
    
    echo "📊 Итог: $success успешно, $failed с ошибками"
}

run_compose() {
    print_header "ШАГ 3: Запуск docker compose"
    
    if [[ ! -f "$COMPOSE_PATH" ]]; then
        echo "❌ Файл $COMPOSE_PATH не найден!"
        echo "💡 Убедитесь, что путь указан правильно"
        return
    fi
    
    echo "📄 Использую docker compose файл: $COMPOSE_PATH"
    echo "🔄 Останавливаю старые контейнеры..."
    docker compose -f "$COMPOSE_PATH" down
    
    echo "🚀 Поднимаю поды..."
    docker compose -f "$COMPOSE_PATH" up -d --build
    
    if [[ $? -eq 0 ]]; then
        echo "✅ Контейнеры успешно запущены!"
        echo "📋 Статус контейнеров:"
        docker compose -f "$COMPOSE_PATH" ps
    else
        echo "❌ Ошибка при запуске docker compose"
    fi
}

full_deploy() {
    print_header "🔥 ПОЛНЫЙ ДЕПЛОЙ"
    build_jars
    copy_configs
    build_images    # ← Здесь уже есть удаление старых образов
    run_compose
    print_header "🚀 Деплой полностью завершен!"
}

stop_all() {
    print_header "Остановка всех контейнеров"
    if [[ -f "$COMPOSE_PATH" ]]; then
        docker compose -f "$COMPOSE_PATH" down
        echo "✅ Контейнеры остановлены"
    else
        echo "❌ Файл $COMPOSE_PATH не найден"
    fi
}

view_logs() {
    print_header "📊 ПРОСМОТР ЛОГОВ КОНТЕЙНЕРОВ"
    
    if [[ ! -f "$COMPOSE_PATH" ]]; then
        echo "❌ Файл $COMPOSE_PATH не найден"
        return
    fi
    
    if ! docker compose -f "$COMPOSE_PATH" ps --services 2>/dev/null | grep -q .; then
        echo "⚠️ Нет запущенных контейнеров. Сначала выполните деплой."
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    echo "Доступные контейнеры:"
    docker compose -f "$COMPOSE_PATH" ps --services
    echo ""
    echo "Выберите действие:"
    echo "  1. 📋 Логи всех контейнеров (последние 50 строк)"
    echo "  2. 🔄 Логи всех контейнеров (в реальном времени)"
    echo "  3. 📋 Логи конкретного контейнера (последние 50 строк)"
    echo "  4. 🔄 Логи конкретного контейнера (в реальном времени)"
    echo "  5. 🔍 Поиск ошибок в логах (ERROR, Exception)"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-5): "
    read -r log_choice
    
    case $log_choice in
        1)
            echo ""
            docker compose -f "$COMPOSE_PATH" logs --tail=50
            ;;
        2)
            echo ""
            echo "🔄 Нажмите Ctrl+C для выхода"
            sleep 2
            docker compose -f "$COMPOSE_PATH" logs -f
            ;;
        3)
            echo ""
            echo -n "Введите имя контейнера: "
            read -r container_name
            docker compose -f "$COMPOSE_PATH" logs --tail=50 "$container_name"
            ;;
        4)
            echo ""
            echo -n "Введите имя контейнера: "
            read -r container_name
            echo "🔄 Нажмите Ctrl+C для выхода"
            sleep 2
            docker compose -f "$COMPOSE_PATH" logs -f "$container_name"
            ;;
        5)
            echo ""
            echo -n "Введите имя контейнера: "
            read -r container_name
            echo ""
            echo "🔍 Ищем ошибки в логах контейнера '$container_name'..."
            echo "═══════════════════════════════════════════════════════════"
            docker compose -f "$COMPOSE_PATH" logs "$container_name" | grep --color=always -E "(ERROR|Exception|WARN|FATAL|SEVERE)"
            if [[ $? -ne 0 ]]; then
                echo "✅ Ошибок не найдено!"
            fi
            ;;
        0)
            return
            ;;
        *)
            echo "❌ Неверный выбор"
            ;;
    esac
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# ПЕРЕЗАПУСК КОНТЕЙНЕРОВ С ОБНОВЛЕНИЕМ КОНФИГА
# ======================================================

restart_container_with_config() {
    print_header "🔄 ПЕРЕЗАПУСК КОНТЕЙНЕРА С ОБНОВЛЕНИЕМ КОНФИГА"
    
    # Проверяем, запущены ли контейнеры
    if ! docker ps --format '{{.Names}}' | grep -q "petproject-"; then
        echo "⚠️ Нет запущенных контейнеров PETPROJECT"
        echo "Сначала выполните деплой (пункт 4)"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    echo "📊 Текущие контейнеры:"
    docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
    echo ""
    
    echo "Выберите действие:"
    echo "  1. ✏️ Редактировать конфиг И перезапустить контейнер"
    echo "  2. 📋 Показать текущий конфиг в контейнере"
    echo "  3. 🔄 Перезапустить контейнер (без редактирования)"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-3): "
    read -r action_choice
    
    case $action_choice in
        1)
            edit_and_restart
            ;;
        2)
            show_config_in_container
            ;;
        3)
            restart_specific_container
            ;;
        0)
            return
            ;;
        *)
            echo "❌ Неверный выбор"
            ;;
    esac
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# ПЕРЕЗАПУСК КОНКРЕТНОГО КОНТЕЙНЕРА
# ======================================================

restart_specific_container() {
    print_header "🔄 ПЕРЕЗАПУСК КОНКРЕТНОГО КОНТЕЙНЕРА С ПЕРЕМОНТИРОВАНИЕМ VOLUMES"
    
    # Определяем команду Docker Compose
    local compose_cmd=""
    if command -v docker &> /dev/null && docker compose version &> /dev/null 2>&1; then
        compose_cmd="docker compose"
    elif command -v docker-compose &> /dev/null; then
        compose_cmd="docker-compose"
    else
        echo "❌ Docker Compose не найден!"
        echo "💡 Установите Docker Compose: https://docs.docker.com/compose/install/"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    # Проверяем, существует ли compose файл
    if [[ ! -f "$COMPOSE_PATH" ]]; then
        echo "❌ docker-compose.yml не найден!"
        echo "   Искал по пути: $COMPOSE_PATH"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    echo "📄 Использую compose файл: $COMPOSE_PATH"
    echo ""
    
    # Получаем список сервисов из docker-compose.yml
    local services=()
    local temp_file=$(mktemp)
    
    $compose_cmd -f "$COMPOSE_PATH" config --services > "$temp_file" 2>/dev/null
    
    while IFS= read -r service; do
        if [[ -n "$service" ]]; then
            services+=("$service")
        fi
    done < "$temp_file"
    
    rm -f "$temp_file"
    
    if [[ ${#services[@]} -eq 0 ]]; then
        echo "❌ Не удалось получить список сервисов из docker-compose.yml"
        echo ""
        echo "📋 Проверьте, что файл содержит секцию 'services:'"
        echo "   cat $COMPOSE_PATH | head -20"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    # Показываем список сервисов с их статусом
    echo "Доступные сервисы:"
    echo ""
    echo "  #  | Сервис                | Контейнер               | Статус"
    echo "-----|-----------------------|-------------------------|-----------------"
    
    local idx=1
    local service_names=()
    for service in "${services[@]}"; do
        service_names+=("$service")
        local container_name=$($compose_cmd -f "$COMPOSE_PATH" ps --format '{{.Name}}' "$service" 2>/dev/null)
        if [[ -z "$container_name" ]]; then
            container_name="не запущен"
        fi
        
        local status="не запущен"
        if [[ "$container_name" != "не запущен" ]]; then
            status=$(docker ps --format '{{.Status}}' --filter "name=$container_name" 2>/dev/null)
            if [[ -z "$status" ]]; then
                status="остановлен"
            fi
        fi
        
        printf "  %2d | %-21s | %-23s | %s\n" "$idx" "$service" "$container_name" "$status"
        ((idx++))
    done
    echo ""
    
    echo "Выберите действие:"
    echo "  1. 🔄 Перезапустить конкретный сервис (с перемонтированием volumes)"
    echo "  2. 🔄 Перезапустить ВСЕ сервисы (с перемонтированием volumes)"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-2): "
    read -r action_choice
    
    case $action_choice in
        1)
            echo ""
            echo -n "Введите номер сервиса для перезапуска (1-${#services[@]}): "
            read -r choice
            
            if [[ ! "$choice" =~ ^[0-9]+$ ]] || [[ "$choice" -lt 1 ]] || [[ "$choice" -gt ${#services[@]} ]]; then
                echo "❌ Неверный номер"
                echo ""
                echo -n "Нажмите Enter, чтобы продолжить..."
                read -r
                return
            fi
            
            local selected_service="${service_names[$((choice-1))]}"
            
            echo ""
            echo "🔄 Перезапускаю сервис: $selected_service"
            echo "   Команда: $compose_cmd -f $COMPOSE_PATH up -d --no-deps --force-recreate $selected_service"
            echo ""
            
            $compose_cmd -f "$COMPOSE_PATH" up -d --no-deps --force-recreate "$selected_service"
            
            if [[ $? -eq 0 ]]; then
                echo ""
                echo "✅ Сервис $selected_service перезапущен с обновленными volumes!"
                echo ""
                echo "📊 Новый статус:"
                $compose_cmd -f "$COMPOSE_PATH" ps "$selected_service"
            else
                echo "❌ Ошибка при перезапуске сервиса $selected_service"
            fi
            ;;
        2)
            echo ""
            echo "🔄 Перезапускаю ВСЕ сервисы..."
            echo "   Команда: $compose_cmd -f $COMPOSE_PATH up -d --force-recreate"
            echo ""
            
            $compose_cmd -f "$COMPOSE_PATH" up -d --force-recreate
            
            if [[ $? -eq 0 ]]; then
                echo ""
                echo "✅ Все сервисы перезапущены с обновленными volumes!"
                echo ""
                echo "📊 Текущий статус всех сервисов:"
                $compose_cmd -f "$COMPOSE_PATH" ps
            else
                echo "❌ Ошибка при перезапуске сервисов"
            fi
            ;;
        0)
            return
            ;;
        *)
            echo "❌ Неверный выбор"
            echo ""
            echo -n "Нажмите Enter, чтобы продолжить..."
            read -r
            ;;
    esac
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# Редактировать конфиг и перезапустить
edit_and_restart() {
    echo ""
    echo "Доступные сервисы:"
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        local container_name="petproject-$lower_name"
        local status=$(docker ps --format '{{.Status}}' --filter "name=$container_name" 2>/dev/null || echo "не запущен")
        echo "  $((i+1))) $app_name (контейнер: $container_name) - $status"
    done
    echo ""
    
    echo -n "Введите номер сервиса (1-${#APP_PATHS[@]}): "
    read -r service_num
    
    if [[ ! "$service_num" =~ ^[0-9]+$ ]] || [[ "$service_num" -lt 1 ]] || [[ "$service_num" -gt ${#APP_PATHS[@]} ]]; then
        echo "❌ Неверный номер"
        return
    fi
    
    local idx=$((service_num-1))
    local app_path="${APP_PATHS[$idx]}"
    local app_name=$(basename "$app_path")
    local lower_name=$(to_lowercase "$app_name")
    local container_name="petproject-$lower_name"
    local config_file="$SCRIPT_DIR/configs/$lower_name/application.yaml"
    
    # Проверяем, запущен ли контейнер
    if ! docker ps --format '{{.Names}}' | grep -q "^$container_name$"; then
        echo "⚠️ Контейнер $container_name не запущен!"
        echo "💡 Сначала выполните деплой (пункт 4)"
        return
    fi
    
    # Создаем папку для конфига, если её нет
    if [[ ! -d "$SCRIPT_DIR/configs/$lower_name" ]]; then
        echo "📁 Создаю папку $SCRIPT_DIR/configs/$lower_name"
        mkdir -p "$SCRIPT_DIR/configs/$lower_name"
    fi
    
    # Создаем файл конфига, если его нет
    if [[ ! -f "$config_file" ]]; then
        echo "📝 Создаю пример конфига: $config_file"
        cat > "$config_file" << 'EOF'
# Application Configuration
# Измените этот файл и сохраните

server:
  port: 8080

database:
  url: jdbc:postgresql://localhost:5432/mydb
  username: user
  password: password

my:
  property: "default-value"
  enabled: true

logging:
  level:
    root: INFO
EOF
    fi
    
    echo ""
    echo "📝 Текущий конфиг:"
    echo "═══════════════════════════════════════════════════════════"
    cat "$config_file"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    
    echo -n "Открыть редактор? (y/n): "
    read -r open_editor
    
    if [[ "$open_editor" == "y" || "$open_editor" == "Y" ]]; then
        if command -v nano &> /dev/null; then
            nano "$config_file"
        elif command -v vim &> /dev/null; then
            vim "$config_file"
        else
            vi "$config_file"
        fi
        echo "✅ Файл сохранен!"
    else
        echo "❌ Редактирование отменено"
        return
    fi
    
    echo ""
    echo -n "🔄 Перезапустить контейнер с новым конфигом? (y/n): "
    read -r confirm_restart
    
    if [[ "$confirm_restart" == "y" || "$confirm_restart" == "Y" ]]; then
        echo ""
        echo "⏳ Перезапускаю $container_name..."
        docker restart "$container_name" 2>/dev/null
        
        if [[ $? -eq 0 ]]; then
            echo "✅ Контейнер $container_name перезапущен!"
            echo ""
            echo "📋 Новый конфиг в контейнере (первые 5 строк):"
            docker exec "$container_name" cat /app/config/application.yaml 2>/dev/null | head -5 || echo "⚠️ Файл не найден"
        else
            echo "❌ Ошибка при перезапуске"
        fi
    else
        echo "❌ Перезапуск отменен"
        echo "💡 Чтобы применить конфиг позже, выполните:"
        echo "   docker restart $container_name"
    fi
}

# Показать конфиг в контейнере
show_config_in_container() {
    echo ""
    echo "Доступные сервисы:"
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_name=$(basename "${APP_PATHS[$i]}")
        local container_name="petproject-app-$((i+1))"
        local status=$(docker ps --format '{{.Status}}' --filter "name=$container_name" 2>/dev/null || echo "не запущен")
        echo "  $((i+1))) $app_name (контейнер: $container_name) - $status"
    done
    echo ""
    
    echo -n "Введите номер сервиса (1-${#APP_PATHS[@]}): "
    read -r service_num
    
    if [[ ! "$service_num" =~ ^[0-9]+$ ]] || [[ "$service_num" -lt 1 ]] || [[ "$service_num" -gt ${#APP_PATHS[@]} ]]; then
        echo "❌ Неверный номер"
        return
    fi
    
    local container_name="petproject-app-$service_num"
    
    if ! docker ps --format '{{.Names}}' | grep -q "^$container_name$"; then
        echo "⚠️ Контейнер $container_name не запущен!"
        return
    fi
    
    echo ""
    echo "📋 Текущий конфиг в контейнере $container_name:"
    echo "═══════════════════════════════════════════════════════════"
    docker exec "$container_name" cat /app/config/application.yaml 2>/dev/null || echo "❌ Файл не найден"
    echo "═══════════════════════════════════════════════════════════"
}

# ======================================================
# ASCII-АРТ "PETPROJECT"
# ======================================================

show_ascii_art() {
    clear
    echo ""
    echo -e "\e[36m"
    cat << "EOF"
     ██████╗ ███████╗████████╗██████╗ ██████╗  ██████╗ ██╗███████╗ ██████╗████████╗
    ██╔═══██╗██╔════╝╚══██╔══╝██╔══██╗██╔══██╗██╔═══██╗██║██╔════╝██╔════╝╚══██╔══╝
    ██║   ██║█████╗     ██║   ██████╔╝██████╔╝██║   ██║██║█████╗  ██║        ██║   
    ██║   ██║██╔══╝     ██║   ██╔═══╝ ██╔══██╗██║   ██║██║██╔══╝  ██║        ██║   
    ╚██████╔╝███████╗   ██║   ██║     ██║  ██║╚██████╔╝██║███████╗╚██████╗   ██║   
     ╚═════╝ ╚══════╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝ ╚═════╝ ╚═╝╚══════╝ ╚═════╝   ╚═╝   
                                                                                    
EOF
    echo -e "\e[0m"
    echo -e "\e[3m\e[33m   ✦ PETPROJECT Deployment System v3.0 ✦\e[0m"
    echo ""
    echo -e "\e[90m═══════════════════════════════════════════════\e[0m"
    echo ""
}

# ======================================================
# ФУНКЦИЯ РЕДАКТИРОВАНИЯ КОНФИГУРАЦИИ
# ======================================================

edit_config() {
    echo ""
    echo "=========================================="
    echo "  📂 НАСТРОЙКИ ПУТЕЙ"
    echo "=========================================="
    echo ""
    echo "Текущая конфигурация:"
    show_current_config
    echo ""
    echo "Выберите действие:"
    echo "  1. ✏️ Изменить путь к docker compose.yml"
    echo "  2. 🔄 Пересоздать конфигурацию заново"
    echo "  3. 📋 Показать текущий конфиг"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-3): "
    read -r edit_choice
    
    case $edit_choice in
        1)
            edit_compose_path
            ;;
        2)
            recreate_config
            ;;
        3)
            show_current_config
            echo ""
            echo -n "Нажмите Enter, чтобы продолжить..."
            read -r
            ;;
        0)
            return
            ;;
        *)
            echo "❌ Неверный выбор"
            ;;
    esac
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# УПРАВЛЕНИЕ SPRING ПРОФИЛЕМ
# ======================================================

manage_profile() {
    echo ""
    echo "=========================================="
    echo "  🎯 УПРАВЛЕНИЕ SPRING ПРОФИЛЕМ"
    echo "=========================================="
    echo ""
    echo "Текущий профиль: ${SPRING_PROFILE:-default}"
    echo ""
    echo "Выберите действие:"
    echo "  1. ✏️ Изменить профиль"
    echo "  2. 📋 Показать текущий профиль"
    echo "  3. 🔄 Скопировать конфиги с текущим профилем"
    echo "  0. Назад в меню"
    echo ""
    echo -n "Ваш выбор (0-3): "
    read -r profile_choice
    
    case $profile_choice in
        1)
            change_profile
            ;;
        2)
            echo ""
            echo "📌 Текущий Spring профиль: ${SPRING_PROFILE:-default}"
            echo ""
            echo -n "Нажмите Enter, чтобы продолжить..."
            read -r
            ;;
        3)
            copy_configs
            ;;
        0)
            return
            ;;
        *)
            echo "❌ Неверный выбор"
            echo -n "Нажмите Enter, чтобы продолжить..."
            read -r
            ;;
    esac
}

# Изменение профиля
change_profile() {
    echo ""
    echo "--- ✏️ ИЗМЕНЕНИЕ SPRING ПРОФИЛЯ ---"
    echo ""
    echo "Текущий профиль: ${SPRING_PROFILE:-default}"
    echo ""
    echo "💡 Введите имя профиля или оставьте пустым для 'default'"
    echo "   Примеры: dev, prod, test, docker, local"
    echo ""
    echo -n "Новый профиль (Enter - default): "
    read -r new_profile
    
    if [[ -z "$new_profile" ]]; then
        SPRING_PROFILE="default"
        echo "✅ Профиль установлен: default"
    else
        SPRING_PROFILE="$new_profile"
        echo "✅ Профиль установлен: $SPRING_PROFILE"
    fi
    
    save_config
    echo ""
    echo "💡 Теперь используйте 'Копировать конфиги' или 'Полный деплой'"
    echo "   для применения конфигов с новым профилем"
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# ФУНКЦИЯ КОПИРОВАНИЯ КОНФИГОВ ИЗ ПРОЕКТОВ
# ======================================================

# ======================================================
# ФУНКЦИЯ КОПИРОВАНИЯ КОНФИГОВ ИЗ ПРОЕКТОВ
# ======================================================

# ======================================================
# ФУНКЦИЯ КОПИРОВАНИЯ КОНФИГОВ ИЗ ПРОЕКТОВ
# ======================================================

copy_configs() {
    print_header "📋 КОПИРОВАНИЕ КОНФИГОВ ИЗ ПРОЕКТОВ"
    
    echo "📌 Текущий Spring профиль: ${SPRING_PROFILE:-default}"
    echo ""
    
    local success=0
    local failed=0
    
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        local config_dir="$SCRIPT_DIR/configs/$lower_name"
        
        echo ""
        echo "📁 Сервис #$((i+1)): $app_name"
        echo "   Проект: $app_path"
        echo "   Целевая папка: $config_dir"
        
        # Проверяем, существует ли папка проекта
        if [[ ! -d "$app_path" ]]; then
            echo "   ❌ Папка проекта не найдена: $app_path"
            ((failed++))
            continue
        fi
        
        # Определяем, какой файл искать в зависимости от профиля
        local found_config=""
        local target_filename=""
        local profile_suffix=""
        
        # Если профиль не default, ищем файл с профилем
        if [[ -n "$SPRING_PROFILE" && "$SPRING_PROFILE" != "default" ]]; then
            profile_suffix="-$SPRING_PROFILE"
        fi
        
        # Список возможных путей (сначала профильный, потом общий)
        local possible_paths=()
        
        # Если указан профиль, сначала ищем профильный файл
        if [[ -n "$profile_suffix" ]]; then
            possible_paths+=(
                "$app_path/src/main/resources/application$profile_suffix.yml"
                "$app_path/src/main/resources/application$profile_suffix.yaml"
                "$app_path/src/main/resources/application$profile_suffix.properties"
                "$app_path/application$profile_suffix.yml"
                "$app_path/application$profile_suffix.yaml"
                "$app_path/application$profile_suffix.properties"
            )
        fi
        
        # Всегда добавляем общие файлы (без профиля)
        possible_paths+=(
            "$app_path/src/main/resources/application.yml"
            "$app_path/src/main/resources/application.yaml"
            "$app_path/src/main/resources/application.properties"
            "$app_path/application.yml"
            "$app_path/application.yaml"
            "$app_path/application.properties"
        )
        
        # Ищем первый существующий файл
        for possible_path in "${possible_paths[@]}"; do
            if [[ -f "$possible_path" ]]; then
                found_config="$possible_path"
                break
            fi
        done
        
        if [[ -z "$found_config" ]]; then
            echo "   ⚠️ application.yml не найден в проекте"
            echo "   💡 Искал в:"
            for p in "${possible_paths[@]}"; do
                echo "      $p"
            done
            ((failed++))
            continue
        fi
        
        # Создаем папку для конфига, если её нет
        mkdir -p "$config_dir"
        
        # Определяем целевое имя файла
        # Если найден профильный файл, сохраняем его имя с профилем
        # Если найден общий, сохраняем как application.yml
        local source_filename=$(basename "$found_config")
        
        if [[ "$source_filename" == application$profile_suffix.* ]] && [[ -n "$profile_suffix" ]]; then
            # Профильный файл — сохраняем имя с профилем
            target_filename="$source_filename"
            local config_type="профильный ($SPRING_PROFILE)"
        else
            # Общий файл — сохраняем как application.yml
            target_filename="application.yml"
            local config_type="общий"
        fi
        
        local target_file="$config_dir/$target_filename"
        
        # Копируем файл
        echo "   📄 Копирую: $found_config → $target_file"
        cp "$found_config" "$target_file"
        
        if [[ $? -eq 0 ]]; then
            echo "   ✅ Конфиг скопирован (тип: $config_type)"
            echo "   📌 Имя в папке конфигов: $target_filename"
            echo "   📌 В контейнере будет доступен как: /app/config/application.yml"
            ((success++))
        else
            echo "   ❌ Ошибка при копировании"
            ((failed++))
        fi
    done
    
    echo ""
    echo "📊 Итог: $success успешно, $failed с ошибками"
    echo ""
    echo "💡 В папках configs лежат файлы с оригинальными именами:"
    echo "   - application.yml — общий конфиг"
    echo "   - application-dev.yml — конфиг для dev профиля"
    echo "   - application-prod.yml — конфиг для prod профиля"
    echo ""
    echo "💡 В контейнерах они всегда доступны как /app/config/application.yml"
    echo "   (монтирование происходит с переименованием в docker-compose.yml)"
    
    if [[ $failed -gt 0 ]]; then
        echo ""
        echo "💡 Если какие-то конфиги не найдены, проверьте:"
        echo "   - Пути к проектам в .petproject_config"
        echo "   - Что файл application.yml лежит в src/main/resources/"
        echo "   - Для профиля '$SPRING_PROFILE' нужен файл application-$SPRING_PROFILE.yml"
    fi
}

# ======================================================
# РЕДАКТИРОВАНИЕ КОНФИГА КОНКРЕТНОГО ПРОЕКТА
# ======================================================

edit_specific_config() {
    print_header "✏️ РЕДАКТИРОВАНИЕ КОНФИГА КОНКРЕТНОГО ПРОЕКТА"
    
    echo "Доступные сервисы:"
    echo ""
    for ((i=0; i<${#APP_PATHS[@]}; i++)); do
        local app_path="${APP_PATHS[$i]}"
        local app_name=$(basename "$app_path")
        local lower_name=$(to_lowercase "$app_name")
        local status=""
        
        # Проверяем, запущен ли контейнер
        if docker ps --format '{{.Names}}' | grep -q "petproject-$lower_name"; then
            status="🟢 запущен"
        else
            status="🔴 остановлен"
        fi
        
        echo "  $((i+1))) $app_name (контейнер: petproject-$lower_name) - $status"
    done
    echo ""
    
    echo -n "Введите номер сервиса (1-${#APP_PATHS[@]}): "
    read -r service_num
    
    if [[ ! "$service_num" =~ ^[0-9]+$ ]] || [[ "$service_num" -lt 1 ]] || [[ "$service_num" -gt ${#APP_PATHS[@]} ]]; then
        echo "❌ Неверный номер"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    local idx=$((service_num-1))
    local app_path="${APP_PATHS[$idx]}"
    local app_name=$(basename "$app_path")
    local lower_name=$(to_lowercase "$app_name")
    local config_dir="$SCRIPT_DIR/configs/$lower_name"
    
    # Проверяем, существует ли папка конфига
    if [[ ! -d "$config_dir" ]]; then
        echo "📁 Папка конфига не найдена. Создаю: $config_dir"
        mkdir -p "$config_dir"
    fi
    
    # Определяем, какой файл конфига есть
    local config_file=""
    local profile_suffix=""
    
    if [[ -n "$SPRING_PROFILE" && "$SPRING_PROFILE" != "default" ]]; then
        profile_suffix="-$SPRING_PROFILE"
    fi
    
    # Ищем профильный файл или общий
    if [[ -n "$profile_suffix" ]]; then
        if [[ -f "$config_dir/application$profile_suffix.yml" ]]; then
            config_file="$config_dir/application$profile_suffix.yml"
        elif [[ -f "$config_dir/application$profile_suffix.yaml" ]]; then
            config_file="$config_dir/application$profile_suffix.yaml"
        fi
    fi
    
    # Если профильный не найден, ищем общий
    if [[ -z "$config_file" ]]; then
        if [[ -f "$config_dir/application.yml" ]]; then
            config_file="$config_dir/application.yml"
        elif [[ -f "$config_dir/application.yaml" ]]; then
            config_file="$config_dir/application.yaml"
        fi
    fi
    
    # Если файл не найден, создаем пример
    if [[ -z "$config_file" ]]; then
        config_file="$config_dir/application.yml"
        echo "📝 Файл конфига не найден. Создаю пример: $config_file"
        cat > "$config_file" << 'EOF'
# Application Configuration
# Измените этот файл и сохраните

server:
  port: 8080

database:
  url: jdbc:postgresql://localhost:5432/mydb
  username: user
  password: password

my:
  property: "default-value"
  enabled: true

logging:
  level:
    root: INFO
EOF
    fi
    
    echo ""
    echo "📝 Текущий конфиг:"
    echo "═══════════════════════════════════════════════════════════"
    cat "$config_file"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    echo "📌 Файл: $config_file"
    echo ""
    
    echo -n "Открыть редактор? (y/n): "
    read -r open_editor
    
    if [[ "$open_editor" == "y" || "$open_editor" == "Y" ]]; then
        if command -v nano &> /dev/null; then
            nano "$config_file"
        elif command -v vim &> /dev/null; then
            vim "$config_file"
        else
            vi "$config_file"
        fi
        echo "✅ Файл сохранен!"
    else
        echo "❌ Редактирование отменено"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    echo ""
    echo "💡 Чтобы применить изменения:"
    echo "   - Если контейнер запущен: используйте пункт 10 или 13 для перезапуска"
    echo "   - Или выполните: docker restart petproject-$lower_name"
    echo ""
    
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# ИЗМЕНЕНИЕ ПУТИ К docker compose
# ======================================================

edit_compose_path() {
    echo ""
    echo "--- ✏️ ИЗМЕНЕНИЕ ПУТИ К docker compose.YML ---"
    echo ""
    echo "Текущий путь: $COMPOSE_PATH"
    echo ""
    echo "💡 Укажите полный путь к файлу docker compose.yml"
    echo "   Например: /home/user/projects/docker compose.yml"
    echo "   Или: ./docker compose.yml (относительно скрипта)"
    echo ""
    echo -n "Новый путь к docker compose.yml: "
    read -r new_compose_path
    
    if [[ -z "$new_compose_path" ]]; then
        echo "❌ Путь не изменен"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    # Проверяем, существует ли файл
    if [[ -f "$new_compose_path" ]]; then
        echo "✅ Файл найден!"
    elif [[ -d "$new_compose_path" ]]; then
        echo "⚠️ Указана папка. Добавляю docker compose.yml"
        new_compose_path="$new_compose_path/docker compose.yml"
        if [[ -f "$new_compose_path" ]]; then
            echo "✅ Файл найден: $new_compose_path"
        else
            echo "⚠️ Файл $new_compose_path не найден, но путь будет сохранен"
        fi
    else
        echo "⚠️ Файл $new_compose_path не найден, но путь будет сохранен"
    fi
    
    COMPOSE_PATH="$new_compose_path"
    save_config
    echo "✅ Путь к docker compose.yml обновлен!"
    
    echo ""
    echo -n "Нажмите Enter, чтобы продолжить..."
    read -r
}

# ======================================================
# ПЕРЕСОЗДАНИЕ КОНФИГУРАЦИИ
# ======================================================

recreate_config() {
    echo ""
    echo "--- 🔄 ПЕРЕСОЗДАНИЕ КОНФИГУРАЦИИ ---"
    echo ""
    echo "⚠️ Это удалит текущую конфигурацию и создаст новую."
    echo -n "Подтвердите (y/n): "
    read -r confirm
    
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "❌ Операция отменена"
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
        return
    fi
    
    # Удаляем старый конфиг
    rm -f "$CONFIG_FILE"
    echo "🗑️ Старый конфиг удален"
    
    # Запускаем создание нового
    create_default_config
    
    # Пауза уже есть внутри create_default_config
}

# ======================================================
# ГЛАВНОЕ МЕНЮ
# ======================================================

show_menu() {
    clear
    show_ascii_art
    
    echo "╔═══════════════════════════════════════════════╗"
    echo "║         🚀  ГЛАВНОЕ МЕНЮ  ДЕПЛОЯ              ║"
    echo "╠═══════════════════════════════════════════════╣"
    echo "║                                               ║"
    echo "║  1. Собрать только JAR-файлы                  ║"
    echo "║  2. Собрать только Docker-образы              ║"
    echo "║  3. Запустить только docker-compose           ║"
    echo "║  4. 🔥 ПОЛНЫЙ ДЕПЛОЙ (1 + 2 + 3)              ║"
    echo "║  5. Остановить все контейнеры (down)          ║"
    echo "║  6. 📂 Настройки путей                        ║"
    echo "║  7. 📋 Показать текущую конфигурацию          ║"
    echo "║  8. 📊 Просмотр логов контейнеров             ║"
    echo "║  9. ⚙️ Управление сервисами                    ║"
    echo "║ 10. 🔄 Перезапустить контейнер с конфигом     ║"
    echo "║ 11. 📋 Скопировать конфиги из проектов        ║"
    echo "║ 12. 🎯 Управление Spring профилем             ║"
    echo "║ 13. 🔄 Перезапустить конкретный контейнер     ║"    # ← НОВЫЙ ПУНКТ
    echo "║ 14. ✏️ Редактировать конфиг проекта            ║"    # ← НОВЫЙ ПУНКТ
    echo "║  0. Выход                                     ║"
    echo "║                                               ║"
    echo "╚═══════════════════════════════════════════════╝"
    echo ""
    echo -e "\e[90mСервисов: ${#APP_PATHS[@]} | Профиль: ${SPRING_PROFILE:-default} | Версия: 3.0\e[0m"
    echo ""
    echo -n "Введите номер команды (0-14): "
}

# ======================================================
# ГЛАВНАЯ ЛОГИКА
# ======================================================

# Загружаем конфигурацию
if ! load_config; then
    echo "⚠️  Конфигурация не найдена. Запускаем первоначальную настройку..."
    sleep 1
    if ! create_default_config; then
        echo "⚠️  Использую конфигурацию по умолчанию..."
        APP_PATHS=(
            "../my-kotlin-app-1"
            "../my-kotlin-app-2"
            "../my-kotlin-app-3"
        )
        DOCKER_PATHS=(
            "../config-project-app-1/docker"
            "../config-project-app-2/docker"
            "../config-project-app-3/docker"
        )
        COMPOSE_PATH="$SCRIPT_DIR/docker compose.yml"
        save_config
        create_directories
    fi
fi

# Основной цикл
while true; do
    show_menu
    read -r choice
    
# В основном цикле добавляем новые пункты
case $choice in
    1) build_jars ;;
    2) build_images ;;
    3) run_compose ;;
    4) full_deploy ;;
    5) stop_all ;;
    6) edit_config ;;
    7) show_current_config ;;
    8) view_logs ;;
    9) manage_services ;;
    10) restart_container_with_config ;;
    11) copy_configs ;;
    12) manage_profile ;;
    13) restart_specific_container ;;    # ← НОВЫЙ ПУНКТ
    14) edit_specific_config ;;          # ← НОВЫЙ ПУНКТ
    0) echo ""; echo "👋 До свидания!"; exit 0 ;;
    *) echo "❌ Неверный выбор. Пожалуйста, введите число от 0 до 14."; sleep 1 ;;
esac
    
    if [[ "$choice" != "0" ]] && [[ "$choice" != "8" ]] && [[ "$choice" != "10" ]]; then
        echo ""
        echo -n "Нажмите Enter, чтобы продолжить..."
        read -r
    fi
done