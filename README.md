# Moodle Docker Setup

A complete Docker setup for running **Moodle 5.0.1** from scratch with PHP 8.2 and MariaDB 11.2.

## Table of contents

- [Quick Start](#quick-start)
  * [1. Clone Repository](#1-clone-repository)
  * [2. Configure Environment](#2-configure-environment)
  * [3. Start Moodle](#3-start-moodle)
  * [4. Access Moodle](#4-access-moodle)
- [Directory Structure](#directory-structure)
- [Technical Specifications](#technical-specifications)
- [Common Commands](#common-commands)
- [Environment Variables](#environment-variables)
  * [Database Settings](#database-settings)
  * [Moodle Database Connection](#moodle-database-connection)
  * [Moodle Site Configuration](#moodle-site-configuration)
  * [Moodle Admin Account](#moodle-admin-account)
  * [Optional Settings](#optional-settings)
- [Common Commands (Extended)](#common-commands-extended)
- [Backup Your Data](#backup-your-data)
- [Security Best Practices](#security-best-practices)
- [Troubleshooting](#troubleshooting)
- [AWS Deployment](#aws-deployment)
  * [Recommended Setup (~$25/month)](#recommended-setup-25month)
  * [Cost Optimization Options](#cost-optimization-options)
    + [1. Reserved Instance (1-year commitment)](#1-reserved-instance-1-year-commitment)
    + [2. Spot Instance (variable availability)](#2-spot-instance-variable-availability)
    + [3. Production Setup with RDS](#3-production-setup-with-rds)
  * [AWS Free Tier (First 12 Months Only)](#aws-free-tier-first-12-months-only)
  * [Deployment Steps](#deployment-steps)
  * [Cost Breakdown Summary](#cost-breakdown-summary)
  * [What's Included in Recommended Setup](#whats-included-in-recommended-setup)
  * [Cost Calculator](#cost-calculator)

## Quick Start - Local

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

## Environment Variables

All configuration is done through the `.env` file:

### Database Settings

| Variable              | Description              | Required |
|-----------------------|--------------------------|----------|
| `MYSQL_ROOT_PASSWORD` | MariaDB root password    | Yes      |
| `MYSQL_DATABASE`      | Moodle database name     | Yes      |
| `MYSQL_USER`          | Database user for Moodle | Yes      |
| `MYSQL_PASSWORD`      | Database password        | Yes      |

### Moodle Database Connection

| Variable             | Description                   | Required |
|----------------------|-------------------------------|----------|
| `MOODLE_DB_HOST`     | Database host (use 'mariadb') | Yes      |
| `MOODLE_DB_NAME`     | Must match MYSQL_DATABASE     | Yes      |
| `MOODLE_DB_USER`     | Must match MYSQL_USER         | Yes      |
| `MOODLE_DB_PASSWORD` | Must match MYSQL_PASSWORD     | Yes      |
| `MOODLE_DB_TYPE`     | Database type (mariadb)       | Yes      |
| `MOODLE_DB_PORT`     | Database port (3306)          | Yes      |

### Moodle Site Configuration

| Variable                | Description               | Required |
|-------------------------|---------------------------|----------|
| `MOODLE_WWW_ROOT`       | Full URL to access Moodle | Yes      |
| `MOODLE_SITE_FULLNAME`  | Full site name            | Yes      |
| `MOODLE_SITE_SHORTNAME` | Short site name           | Yes      |

### Moodle Admin Account

| Variable                | Description              | Required |
|-------------------------|--------------------------|----------|
| `MOODLE_ADMIN_USER`     | Admin username           | Yes      |
| `MOODLE_ADMIN_PASSWORD` | Admin password (strong!) | Yes      |
| `MOODLE_ADMIN_EMAIL`    | Admin email address      | Yes      |

### Optional Settings

| Variable      | Description          | Default |
|---------------|----------------------|---------|
| `MOODLE_PORT` | Host port for Moodle | 8080    |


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

Estimated monthly costs for running this Moodle setup on AWS with light usage (2-3 concurrent users during peak hours, 0-1 during off-peak).

### Recommended Setup (~$25/month)

| Resource            | Specification                 | Monthly Cost   |
|---------------------|-------------------------------|----------------|
| **EC2 Instance**    | t3.small (2 vCPU, 2GB RAM)    | ~$15           |
| **EBS Storage**     | 30GB General Purpose SSD      | ~$3            |
| **EBS Snapshots**   | Daily backups (30GB retained) | ~$1.50         |
| **Data Transfer**   | First 1TB free, minimal usage | ~$1            |
| **Route 53**        | Hosted zone for domain        | ~$0.50         |
| **Elastic IP**      | Free while instance running   | $0             |
| **CloudWatch**      | Basic monitoring (free tier)  | $0             |
| **SSL Certificate** | AWS Certificate Manager       | $0             |
| **Total**           |                               | **~$21/month** |

**With Custom Domain + Backups: ~$25/month**

### Cost Optimization Options

#### 1. Reserved Instance (1-year commitment)

Save ~40% by committing to 1 year upfront:
- **t3.small Reserved:** ~$9/month
- **EBS Storage + Snapshots:** ~$4.50/month
- **Route 53 + other:** ~$1.50/month
- **Total:** **~$15/month**

#### 2. Spot Instance (variable availability)

Save ~70% with potential 2-minute termination notice:
- **t3.small Spot:** ~$5-6/month
- **EBS Storage + Snapshots:** ~$4.50/month
- **Route 53 + other:** ~$1.50/month
- **Total:** **~$11-12/month**
- ⚠️ **Risk:** Instance can be terminated during high AWS demand

#### 3. Production Setup with RDS

More reliable database with automatic backups:
- **EC2 t3.small:** ~$15/month
- **RDS db.t3.micro:** ~$15/month
- **EBS Storage:** ~$3/month
- **RDS Snapshots:** Included in RDS pricing
- **Route 53 + other:** ~$1.50/month
- **Total:** **~$35/month**

### AWS Free Tier (First 12 Months Only)

New AWS accounts get 12 months of free tier:
- **750 hours/month** of t2.micro (1 vCPU, 1GB RAM)
- **30GB EBS storage**
- **15GB data transfer out**
- **Route 53:** First hosted zone is $0.50/month (not free)
- **Total:** **~$0.50/month** for first year (domain hosting only)

⚠️ **Note:** t2.micro (1GB RAM) is minimal for Moodle. Monitor performance closely.

### Deployment Steps

1. Launch EC2 instance (t3.small recommended)
2. Attach or create 30GB EBS volume
3. Configure Security Group:
   - Allow inbound: Port 8080 (or 80/443)
   - Allow SSH: Port 22 (your IP only)
4. Allocate Elastic IP and associate with instance
5. (Optional) Configure Route 53:
   - Create hosted zone for your domain
   - Point domain to Elastic IP
6. Update `.env` file:
   - Set `MOODLE_WWW_ROOT` to your domain or public IP
   - Example: `MOODLE_WWW_ROOT=http://your-domain.com`
7. Deploy using Docker Compose
8. (Optional) Set up Application Load Balancer with SSL certificate for HTTPS
9. Enable automated EBS snapshots for backups

### Cost Breakdown Summary

| Setup Type                  | Monthly Cost | Best For                        |
|-----------------------------|--------------|---------------------------------|
| **Minimal (Free Tier)**     | ~$0.50       | Testing, first year only        |
| **Spot Instance**           | ~$11-12      | Development, non-critical       |
| **On-Demand (Recommended)** | ~$25         | Production, predictable costs   |
| **Reserved Instance**       | ~$15         | Long-term (1+ year) commitment  |
| **Production + RDS**        | ~$35         | High availability, auto backups |

### What's Included in Recommended Setup

✅ **Compute:** Reliable t3.small instance (2GB RAM)  
✅ **Storage:** 30GB for all data  
✅ **Backups:** Daily automated snapshots  
✅ **Domain:** Custom domain support via Route 53  
✅ **SSL:** Free HTTPS certificate  
✅ **Monitoring:** Basic CloudWatch metrics  
✅ **IP:** Static Elastic IP address

### Cost Calculator

Use the [AWS Pricing Calculator](https://calculator.aws.amazon.com/) for exact pricing based on your region and specific requirements.
