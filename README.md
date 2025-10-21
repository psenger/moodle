# Moodle Docker Setup

A complete Docker setup for running **Moodle 5.0.1** from scratch with PHP 8.2 and MariaDB 11.2.

## Quick Start

### 1. Clone Repository
```bash
git clone <your-repo-url>
cd moodle-docker
```

### 2. Configure Environment
```bash
# Copy the example environment file
cp .env.example .env

# Edit with your secure passwords
nano .env
```

**⚠️ CRITICAL - Change these in `.env` before starting:**
- `MYSQL_ROOT_PASSWORD`
- `MYSQL_PASSWORD` (must match `MOODLE_DB_PASSWORD`)
- `MOODLE_ADMIN_PASSWORD`
- `MOODLE_WWW_ROOT` (update if not using localhost)

### 3. Start Moodle
```bash
# Build and start (first time takes 2-3 minutes)
docker compose up -d --build

# Watch the installation
docker compose logs -f moodle
```

### 4. Access Moodle
Open browser to: `http://localhost:8080`

Login with credentials from your `.env`:
- Username: value of `MOODLE_ADMIN_USER`
- Password: value of `MOODLE_ADMIN_PASSWORD`

Done!

## Directory Structure

```
moodle-docker/
├── docker-compose.yml      # Docker Compose configuration
├── Dockerfile              # Custom Moodle image
├── docker-entrypoint.sh    # Initialization script
├── .env                    # Your configuration (not in git)
├── .env.example            # Example configuration
├── .gitignore              # Git ignore rules
├── .dockerignore           # Docker ignore rules
├── remove-data.sh          # Data cleanup script
├── database/               # MariaDB data (host mount)
│   └── .gitkeep
└── moodle_content/         # User uploads (host mount)
    └── .gitkeep

Note: moodle_app/ uses a Docker named volume (not visible on host)
```

## Technical Specifications

- **Moodle Version:** 5.0.1 (downloaded during build)
- **PHP Version:** 8.2 with required extensions
- **Database:** MariaDB 11.2
- **Web Server:** Apache 2.4

## Common Commands

```bash
# View logs
docker compose logs -f

# Stop services
docker compose down

# Restart services
docker compose restart

# Rebuild after changes
docker compose up -d --build

# Access Moodle files in Docker volume
docker compose exec moodle ls -la /var/www/html/

# Copy file from Moodle volume
docker cp moodle-app:/var/www/html/theme/mytheme ./
```

---

## Environment Variables

All configuration is done through the `.env` file:

### Database Settings
| Variable | Description | Required |
|----------|-------------|----------|
| `MYSQL_ROOT_PASSWORD` | MariaDB root password | Yes |
| `MYSQL_DATABASE` | Moodle database name | Yes |
| `MYSQL_USER` | Database user for Moodle | Yes |
| `MYSQL_PASSWORD` | Database password | Yes |

### Moodle Database Connection
| Variable | Description | Required |
|----------|-------------|----------|
| `MOODLE_DB_HOST` | Database host (use 'mariadb') | Yes |
| `MOODLE_DB_NAME` | Must match MYSQL_DATABASE | Yes |
| `MOODLE_DB_USER` | Must match MYSQL_USER | Yes |
| `MOODLE_DB_PASSWORD` | Must match MYSQL_PASSWORD | Yes |
| `MOODLE_DB_TYPE` | Database type (mariadb) | Yes |
| `MOODLE_DB_PORT` | Database port (3306) | Yes |

### Moodle Site Configuration
| Variable | Description | Required |
|----------|-------------|----------|
| `MOODLE_WWW_ROOT` | Full URL to access Moodle | Yes |
| `MOODLE_SITE_FULLNAME` | Full site name | Yes |
| `MOODLE_SITE_SHORTNAME` | Short site name | Yes |

### Moodle Admin Account
| Variable | Description | Required |
|----------|-------------|----------|
| `MOODLE_ADMIN_USER` | Admin username | Yes |
| `MOODLE_ADMIN_PASSWORD` | Admin password (strong!) | Yes |
| `MOODLE_ADMIN_EMAIL` | Admin email address | Yes |

### Optional Settings
| Variable | Description | Default |
|----------|-------------|---------|
| `MOODLE_PORT` | Host port for Moodle | 8080 |

---

That's it! Clone, configure `.env`, and run `docker compose up -d --build`

## Common Commands (Extended)

```bash
# Build the image (after Dockerfile changes)
docker compose build --no-cache

# Start services
docker compose up -d

# View all logs
docker compose logs -f

# View Moodle logs only
docker compose logs -f moodle

# View database logs only
docker compose logs -f mariadb

# Stop services
docker compose down

# Restart services
docker compose restart

# Rebuild and restart
docker compose up -d --build

# Execute commands in Moodle container
docker compose exec moodle bash

# Run Moodle CLI commands
docker compose exec moodle php admin/cli/maintenance.php --enable
```

## Backup Your Data

```bash
# Stop containers
docker compose down

# Backup database and content
tar -czf moodle-backup-$(date +%Y%m%d).tar.gz database/ moodle_content/ .env

# Backup Moodle app files from Docker volume
docker run --rm -v moodle_moodle_app:/data -v $(pwd):/backup alpine \
  tar czf /backup/moodle-app-$(date +%Y%m%d).tar.gz -C /data .

# Restart
docker compose up -d
```

## Security Best Practices

1. Change all default passwords in `.env`
2. Never commit `.env` to git
3. Use strong passwords (16+ characters)
4. Keep Docker images updated: `docker compose pull && docker compose up -d`
5. For production: use HTTPS with a reverse proxy

## Troubleshooting

**Containers won't start:**
```bash
docker compose logs
```

**Database connection errors:**
- Check passwords match in `.env`
- View database logs: `docker compose logs mariadb`

**Start fresh (deletes all data!):**
```bash
./remove-data.sh
docker compose up -d --build
```

## AWS Deployment

1. Use EC2 instance (t3.small or larger for production)
2. Open port 8080 in Security Groups
3. Update `MOODLE_WWW_ROOT` in `.env` with your domain
4. Consider RDS for database in production
5. Use Application Load Balancer with SSL for HTTPS