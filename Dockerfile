version: '3.8'

services:
  mariadb:
    image: mariadb:11.2
    container_name: moodle-mariadb
    restart: unless-stopped
    env_file:
      - .env
    environment:
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      MYSQL_DATABASE: ${MYSQL_DATABASE}
      MYSQL_USER: ${MYSQL_USER}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD}
    command: --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci --innodb-file-format=Barracuda --innodb-file-per-table=1 --innodb-large-prefix=1
    volumes:
      - ./database:/var/lib/mysql
    networks:
      - moodle-network
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 30s
      timeout: 10s
      retries: 5

  moodle:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: moodle-app
    restart: unless-stopped
    depends_on:
      mariadb:
        condition: service_healthy
    env_file:
      - .env
    environment:
      MOODLE_DB_HOST: mariadb
      MOODLE_DB_NAME: ${MYSQL_DATABASE}
      MOODLE_DB_USER: ${MYSQL_USER}
      MOODLE_DB_PASSWORD: ${MYSQL_PASSWORD}
      MOODLE_DB_TYPE: mariadb
      MOODLE_DB_PORT: 3306
      MOODLE_WWW_ROOT: ${MOODLE_WWW_ROOT}
      MOODLE_DATA_ROOT: /var/moodledata
      MOODLE_ADMIN_USER: ${MOODLE_ADMIN_USER}
      MOODLE_ADMIN_PASSWORD: ${MOODLE_ADMIN_PASSWORD}
      MOODLE_ADMIN_EMAIL: ${MOODLE_ADMIN_EMAIL}
      MOODLE_SITE_FULLNAME: ${MOODLE_SITE_FULLNAME}
      MOODLE_SITE_SHORTNAME: ${MOODLE_SITE_SHORTNAME}
    ports:
      - "${MOODLE_PORT:-8080}:80"
    volumes:
      # Use named volume for app code (persists, but not on host)
      - moodle_app:/var/www/html
      # Host mount for user content
      - ./moodle_content:/var/moodledata
    networks:
      - moodle-network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 90s

networks:
  moodle-network:
    driver: bridge

volumes:
  moodle_app: