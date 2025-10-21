#!/bin/bash
set -e

# If /var/www/html is empty (volume mounted but empty), copy Moodle files from image
if [ ! -f /var/www/html/index.php ]; then
    echo "Initializing Moodle files in volume..."
    # The Dockerfile puts files here, now we need to check if they exist
    if [ -d /usr/src/moodle ]; then
        cp -rp /usr/src/moodle/* /var/www/html/
        chown -R www-data:www-data /var/www/html
        echo "Moodle files copied to volume!"
    else
        echo "ERROR: Moodle source files not found!"
        exit 1
    fi
fi

# Ensure correct permissions always
chown -R www-data:www-data /var/www/html /var/moodledata
chmod -R 755 /var/moodledata

# Wait for database to be ready
echo "Waiting for database..."
until nc -z -v -w30 $MOODLE_DB_HOST $MOODLE_DB_PORT
do
  echo "Waiting for database connection..."
  sleep 5
done
echo "Database is ready!"

# Check if config.php exists (in root, not public/)
if [ ! -f /var/www/html/config.php ]; then
    echo "Creating config.php..."
    
    cat > /var/www/html/config.php <<EOF
<?php  // Moodle configuration file

unset(\$CFG);
global \$CFG;
\$CFG = new stdClass();

\$CFG->dbtype    = '${MOODLE_DB_TYPE}';
\$CFG->dblibrary = 'native';
\$CFG->dbhost    = '${MOODLE_DB_HOST}';
\$CFG->dbname    = '${MOODLE_DB_NAME}';
\$CFG->dbuser    = '${MOODLE_DB_USER}';
\$CFG->dbpass    = '${MOODLE_DB_PASSWORD}';
\$CFG->prefix    = 'mdl_';
\$CFG->dboptions = array (
  'dbpersist' => 0,
  'dbport' => ${MOODLE_DB_PORT},
  'dbsocket' => '',
  'dbcollation' => 'utf8mb4_unicode_ci',
);

\$CFG->wwwroot   = '${MOODLE_WWW_ROOT}';
\$CFG->dataroot  = '${MOODLE_DATA_ROOT}';
\$CFG->admin     = 'admin';

\$CFG->directorypermissions = 0777;

require_once(__DIR__ . '/lib/setup.php');

// There is no php closing tag in this file,
// it is intentional because it prevents trailing whitespace problems!
EOF

    chown www-data:www-data /var/www/html/config.php
    chmod 640 /var/www/html/config.php
    
    echo "config.php created successfully!"
    
    # Check if Moodle needs installation
    echo "Checking if Moodle installation is needed..."
    
    # Run Moodle CLI installer (admin/cli paths are relative to root)
    if ! php /var/www/html/admin/cli/check_database_schema.php > /dev/null 2>&1; then
        echo "Installing Moodle..."
        
        php /var/www/html/admin/cli/install_database.php \
            --agree-license \
            --fullname="${MOODLE_SITE_FULLNAME}" \
            --shortname="${MOODLE_SITE_SHORTNAME}" \
            --adminuser="${MOODLE_ADMIN_USER}" \
            --adminpass="${MOODLE_ADMIN_PASSWORD}" \
            --adminemail="${MOODLE_ADMIN_EMAIL}"
        
        echo "Moodle installation completed!"
    else
        echo "Moodle database already exists, skipping installation."
    fi
else
    echo "config.php already exists, skipping configuration."
fi

# Ensure correct permissions
chown -R www-data:www-data /var/www/html /var/moodledata
chmod -R 755 /var/moodledata

echo "Starting Apache..."
exec "$@"