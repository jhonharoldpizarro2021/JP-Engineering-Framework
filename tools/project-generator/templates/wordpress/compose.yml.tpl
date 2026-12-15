name: __WORDPRESS_COMPOSE_PROJECT__

services:
  wordpress:
    image: wordpress:apache
    container_name: __WORDPRESS_CONTAINER_NAME__
    restart: unless-stopped
    env_file:
      - ../../../runtime/project-generator/wordpress.env
    environment:
      WORDPRESS_CONFIG_EXTRA: |
        define('WP_ENVIRONMENT_TYPE', 'local');
        define('DISALLOW_FILE_EDIT', true);
    ports:
      - "__WORDPRESS_PORT__:80"
    volumes:
      - wordpress-data:/var/www/html
    networks:
      - shared

  wp-cli:
    image: wordpress:cli
    user: "33:33"
    working_dir: /var/www/html
    env_file:
      - ../../../runtime/project-generator/wordpress.env
    environment:
      HOME: /tmp
      WP_CLI_CACHE_DIR: /tmp/wp-cli-cache
    volumes:
      - wordpress-data:/var/www/html
    networks:
      - shared

networks:
  shared:
    external: true
    name: __SHARED_NETWORK_NAME__

volumes:
  wordpress-data:
    name: __WORDPRESS_VOLUME_NAME__
