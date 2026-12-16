FROM php:8.2-apache
RUN apt-get update && apt-get install -y libgmp-dev && docker-php-ext-install mysqli pdo pdo_mysql gmp && rm -rf /var/lib/apt/lists/*
