# Moodle Docker Setup

A complete Docker setup for running **Moodle 5.0.1** from scratch with PHP 8.2 and MariaDB 10.11.

## Quick Start

### 1. Clone or Download Repository
```bash
git clone <your-repo-url>
cd moodle-docker
```

### 2. Configure Environment Variables
```bash
# Copy the example environment file
cp .env.example .env

# Edit the .env file with your own values
nano .env  # or use your preferred editor
```

**⚠️ CRITICAL:** Change ALL passwords in the `.env` file before starting!
- `MYSQL_ROOT_PASSWORD`
- `MYSQL_PASSWORD` (must match `MOODLE_DB_PASSWORD`)
- `MOODLE_ADMIN_PASSWORD`
- `MOODLE_WWW_ROOT` (update with your domain/IP if not using localhost)

### 3. Build and Start Moodle
```bash
# Build the Docker image (first time only)
docker-compose build

# Start the services
docker-compose up -d
```

**First startup takes 2-3 minutes** as it downloads Moodle, configures the database, and runs the installer.

### 4. Access Moodle
Open your browser to: `http://localhost:8080`

Login with the credentials you set in `.env`:
- Username: (value of `MOODLE_USERNAME`)
- Password: (value of `MOODLE_PASSWORD`)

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
├── database/
│   └── .gitkeep            # MariaDB data files (ignored by git)
├── moodle_app/
│   └── .gitkeep            # Moodle application code (ignored by git)
└── moodle_content/
    └── .gitkeep            # User uploads and course content (ignored by git)
```

## Technical Specifications

- **Moodle Version:** 5.0.1 (downloaded during build)
- **PHP Version:** 8.2 with required extensions
- **Database:** MariaDB 11.2
- **Web Server:** Apache 2.4

## Common Commands

```bash
# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Restart services
docker-compose restart

# Rebuild after changes
docker-compose up -d --build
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

That's it! Clone, configure `.env`, and run `docker-compose up -d --build`

## Common Commands

```bash
# Build the image (after Dockerfile changes)
docker-compose build --no-cache

# Start services
docker-compose up -d

# View all logs
docker-compose logs -f

# View Moodle logs only
docker-compose logs -f moodle

# View database logs only
docker-compose logs -f mariadb

# Stop services
docker-compose down

# Restart services
docker-compose restart

# Rebuild and restart
docker-compose up -d --build

# Execute commands in Moodle container
docker-compose exec moodle bash

# Run Moodle CLI commands
docker-compose exec moodle php admin/cli/maintenance.php --enable
```

## Backup Your Data

```bash
# Stop containers
docker-compose down

# Backup everything
tar -czf moodle-backup-$(date +%Y%m%d).tar.gz database/ moodle_app/ moodle_content/ .env

# Restart
docker-compose up -d
```

## Security Best Practices

1. **Always change default passwords** in `.env`
2. **Never commit `.env`** to version control (add to `.gitignore`)
3. Use strong passwords (minimum 16 characters, mixed case, numbers, symbols)
4. Keep your `.env` file secure (set permissions: `chmod 600 .env`)
5. Regularly update Docker images: `docker-compose pull && docker-compose up -d`
6. For production, use HTTPS with a reverse proxy (nginx/traefik)

## Troubleshooting

**Containers won't start:**
```bash
docker-compose logs
```

**Database connection errors:**
- Check passwords match in `.env`
- View database logs: `docker-compose logs mariadb`

**Start fresh (deletes all data!):**
```bash
docker-compose down -v
sudo rm -rf database/* moodle_app/* moodle_content/*
docker-compose up -d --build
```

## AWS Deployment Tips

For AWS deployment:
1. Use an EC2 instance (t2.micro for testing, t3.small+ for production)
2. Attach an EBS volume for persistent storage
3. Configure Security Groups to allow ports 8080/8443
4. Consider using RDS for MariaDB in production
5. Use Application Load Balancer with SSL certificate for HTTPS
6. Store `.env` in AWS Secrets Manager for better security

## Support

For Moodle-specific issues, visit: https://moodle.org/support/
For Docker issues, check: https://docs.docker.com/