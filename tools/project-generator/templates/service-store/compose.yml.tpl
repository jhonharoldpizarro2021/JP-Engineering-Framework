name: __SERVICE_STORE_COMPOSE_PROJECT__

services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: __SERVICE_STORE_CONTAINER_NAME__
    restart: "no"
    working_dir: /var/www/html
    env_file:
      - ../../../runtime/project-generator/service-store.env
    ports:
      - "__SERVICE_STORE_PORT__:80"
    volumes:
      - ./:/var/www/html
      - composer-vendor:/var/www/html/vendor
      - node-modules:/var/www/html/node_modules
      - shop-node-modules:/var/www/html/packages/Webkul/Shop/node_modules
      - admin-node-modules:/var/www/html/packages/Webkul/Admin/node_modules
      - app-storage:/var/www/html/storage
      - bootstrap-cache:/var/www/html/bootstrap/cache
    networks:
      - shared
    healthcheck:
      test: ["CMD", "jpef-service-store-healthcheck"]
      interval: 15s
      timeout: 5s
      retries: 30
      start_period: 900s

networks:
  shared:
    external: true
    name: __SHARED_NETWORK_NAME__

volumes:
  composer-vendor:
    name: __SERVICE_STORE_VENDOR_VOLUME__
  node-modules:
    name: __SERVICE_STORE_NODE_VOLUME__
  shop-node-modules:
    name: __SERVICE_STORE_SHOP_NODE_VOLUME__
  admin-node-modules:
    name: __SERVICE_STORE_ADMIN_NODE_VOLUME__
  app-storage:
    name: __SERVICE_STORE_STORAGE_VOLUME__
  bootstrap-cache:
    name: __SERVICE_STORE_CACHE_VOLUME__
