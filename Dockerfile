FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libzip-dev \
    libicu-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    libonig-dev \
    ghostscript \
    cron \
    git \
    unzip \
    curl \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Configure PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    mysqli \
    pdo_mysql \
    opcache \
    intl \
    zip \
    soap \
    exif \
    mbstring

# Install additional recommended extensions
RUN pecl install redis \
    && docker-php-ext-enable redis

# Configure PHP settings for Moodle
RUN { \
    echo 'memory_limit = 256M'; \
    echo 'upload_max_filesize = 64M'; \
    echo 'post_max_size = 64M'; \
    echo 'max_execution_time = 300'; \
    echo 'max_input_vars = 5000'; \
    echo 'file_uploads = On'; \
    echo 'session.save_handler = files'; \
    echo 'session.auto_start = 0'; \
    echo 'session.use_cookies = 1'; \
    echo 'session.use_only_cookies = 1'; \
    echo 'session.use_trans_sid = 0'; \
    } > /usr/local/etc/php/conf.d/moodle.ini

# Configure OPcache for Moodle
RUN { \
    echo 'opcache.enable = 1'; \
    echo 'opcache.memory_consumption = 128'; \
    echo 'opcache.max_accelerated_files = 8000'; \
    echo 'opcache.revalidate_freq = 60'; \
    echo 'opcache.use_cwd = 1'; \
    echo 'opcache.validate_timestamps = 1'; \
    echo 'opcache.save_comments = 1'; \
    echo 'opcache.enable_file_override = 0'; \
    } > /usr/local/etc/php/conf.d/opcache-recommended.ini

# Enable Apache modules
RUN a2enmod rewrite expires headers ssl

# Set working directory
WORKDIR /var/www/html

# Download and extract Moodle
ARG MOODLE_VERSION=501
RUN curl -o moodle.tgz -fSL "https://packaging.moodle.org/stable${MOODLE_VERSION}/moodle-latest-${MOODLE_VERSION}.tgz" \
    && tar -xzf moodle.tgz --strip-components=1 \
    && rm moodle.tgz

# Create moodledata directory with correct permissions
RUN mkdir -p /var/moodledata \
    && chown -R www-data:www-data /var/moodledata /var/www/html \
    && chmod -R 755 /var/moodledata

# Copy initialization script
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["apache2-foreground"]