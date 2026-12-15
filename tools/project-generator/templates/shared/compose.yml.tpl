name: __SHARED_COMPOSE_PROJECT__

services:
  mysql:
    image: mysql:8.4
    container_name: __MYSQL_CONTAINER_NAME__
    restart: unless-stopped
    env_file:
      - ./mysql.env
    volumes:
      - mysql-data:/var/lib/mysql
      - ./initdb:/docker-entrypoint-initdb.d:ro
    networks:
      shared:
        aliases:
          - mysql
    healthcheck:
      test:
        [
          "CMD-SHELL",
          "MYSQL_PWD=$$MYSQL_ROOT_PASSWORD mysql --protocol=SOCKET --socket=/var/run/mysqld/mysqld.sock --user=root --execute='SELECT 1;' --silent"
        ]
      interval: 10s
      timeout: 5s
      retries: 60
      start_period: 30s

  phpmyadmin:
    image: phpmyadmin:5.2-apache
    container_name: __PHPMYADMIN_CONTAINER_NAME__
    restart: unless-stopped
    environment:
      PMA_HOST: mysql
      PMA_PORT: 3306
      UPLOAD_LIMIT: 256M
    ports:
      - "8081:80"
    networks:
      - shared
    depends_on:
      mysql:
        condition: service_healthy

  mailpit:
    image: axllent/mailpit:v1.21
    container_name: __MAILPIT_CONTAINER_NAME__
    restart: unless-stopped
    ports:
      - "1025:1025"
      - "8025:8025"
    networks:
      shared:
        aliases:
          - mailpit

networks:
  shared:
    name: __SHARED_NETWORK_NAME__

volumes:
  mysql-data:
    name: __MYSQL_VOLUME_NAME__
