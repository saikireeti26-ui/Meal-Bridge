# Meal Bridge - Production Deployment Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Docker Setup (Recommended)](#docker-setup)
3. [Manual Deployment](#manual-deployment)
4. [Environment Configuration](#environment-configuration)
5. [SSL/TLS Setup](#ssltls-setup)
6. [Monitoring & Logging](#monitoring--logging)
7. [Backup & Recovery](#backup--recovery)
8. [Scaling & Performance](#scaling--performance)
9. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required
- Docker & Docker Compose (for Docker setup)
- Python 3.13+
- PostgreSQL 14+
- Redis 7+
- Nginx (for manual setup)
- Gunicorn
- 2GB+ RAM
- 20GB+ disk space

### Server Requirements
- **Minimum**: 2 CPU cores, 2GB RAM, 20GB SSD (Development)
- **Recommended**: 4 CPU cores, 4GB RAM, 50GB SSD (Production)
- **Scalable**: 8+ CPU cores, 8GB+ RAM, 100GB+ SSD (High-traffic)

### Domain & SSL
- Valid domain name
- SSL certificate (Free: Let's Encrypt)
- DNS configured

---

## Docker Setup (Recommended)

### 1. Clone Repository
```bash
cd /opt
git clone https://github.com/yourusername/meal-bridge.git
cd meal-bridge
```

### 2. Configure Environment
```bash
# Copy example environment file
cp .env.example .env

# Edit with your settings
nano .env

# Generate Django SECRET_KEY
python3 -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'
```

### 3. Build and Start Services
```bash
# Build images
docker-compose -f docker-compose.prod.yml build

# Start all services
docker-compose -f docker-compose.prod.yml up -d

# Check status
docker-compose -f docker-compose.prod.yml ps

# View logs
docker-compose -f docker-compose.prod.yml logs -f backend
```

### 4. Initialize Database
```bash
# Run migrations
docker-compose -f docker-compose.prod.yml exec backend \
  python manage.py migrate

# Create superuser
docker-compose -f docker-compose.prod.yml exec backend \
  python manage.py createsuperuser

# Collect static files
docker-compose -f docker-compose.prod.yml exec backend \
  python manage.py collectstatic --noinput
```

### 5. SSL Certificate Setup (Let's Encrypt)
```bash
# Install certbot
sudo apt-get install certbot python3-certbot-nginx

# Generate certificate
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com

# Copy to container volume
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ./ssl/cert.pem
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ./ssl/key.pem
sudo chown 1000:1000 ./ssl/*

# Restart Nginx
docker-compose -f docker-compose.prod.yml restart nginx
```

---

## Manual Deployment

### 1. System Setup
```bash
# Update system
sudo apt-get update && sudo apt-get upgrade -y

# Install dependencies
sudo apt-get install -y \
  python3.13 python3.13-venv python3.13-dev \
  postgresql postgresql-contrib \
  redis-server \
  nginx \
  curl wget git supervisor

# Create app user
sudo useradd -m -s /bin/bash appuser
sudo usermod -aG sudo appuser
```

### 2. PostgreSQL Setup
```bash
# Start PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Run setup script
sudo -u postgres psql -f scripts/setup_postgres.sql

# Verify
sudo -u postgres psql -l | grep meal_bridge
```

### 3. Redis Setup
```bash
# Start Redis
sudo systemctl start redis-server
sudo systemctl enable redis-server

# Test connection
redis-cli ping
# Should return: PONG
```

### 4. Application Setup
```bash
# Create app directory
sudo mkdir -p /opt/meal-bridge
sudo chown appuser:appuser /opt/meal-bridge
cd /opt/meal-bridge

# Clone repository
git clone https://github.com/yourusername/meal-bridge.git .

# Create virtual environment
python3.13 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements_production.txt

# Configure environment
cp .env.example .env
# Edit .env with your production settings

# Setup database
python Meal\ Bridge/Food/manage.py migrate
python Meal\ Bridge/Food/manage.py createsuperuser
python Meal\ Bridge/Food/manage.py collectstatic --noinput
```

### 5. Gunicorn Setup
```bash
# Test gunicorn (inside activated venv)
gunicorn --bind 127.0.0.1:8000 foodsave_config.wsgi:application

# Install systemd service
sudo cp systemd/meal-bridge.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable meal-bridge.service
sudo systemctl start meal-bridge.service

# Check status
sudo systemctl status meal-bridge.service
```

### 6. Celery Setup
```bash
# Install supervisor for Celery
sudo apt-get install supervisor -y

# Copy supervisor config
sudo cp deployment/supervisor-celery.conf /etc/supervisor/conf.d/meal-bridge-celery.conf

# Update supervisor
sudo supervisorctl reread
sudo supervisorctl update

# Check Celery worker
sudo supervisorctl status meal-bridge-celery:*
```

### 7. Nginx Setup
```bash
# Copy nginx config
sudo cp nginx.conf /etc/nginx/nginx.conf

# Test configuration
sudo nginx -t

# Start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
sudo systemctl status nginx
```

### 8. SSL Certificate (Let's Encrypt)
```bash
# Install Certbot
sudo apt-get install certbot python3-certbot-nginx -y

# Generate certificate
sudo certbot certonly --nginx -d yourdomain.com -d www.yourdomain.com

# Auto-renewal
sudo certbot renew --dry-run
# Should show "Congratulations, all renewals succeeded"
```

---

## Environment Configuration

### Production .env Template
```bash
# Copy to /etc/meal-bridge/.env.production (systemd services reference this)
SECRET_KEY=your-super-secret-key-generate-new
DEBUG=False
ENVIRONMENT=production

# Database
DB_NAME=meal_bridge_db
DB_USER=meal_bridge_user
DB_PASSWORD=your_secure_password
DB_HOST=localhost
DB_PORT=5432

# Redis
REDIS_URL=redis://localhost:6379/0
REDIS_PASSWORD=your_redis_password

# Domain
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com,api.yourdomain.com
CSRF_COOKIE_DOMAIN=yourdomain.com
FRONTEND_URL=https://yourdomain.com
API_URL=https://api.yourdomain.com
CORS_ALLOWED_ORIGINS=https://yourdomain.com,https://www.yourdomain.com

# AWS S3 (if using instead of Cloudinary)
# AWS_ACCESS_KEY_ID=
# AWS_SECRET_ACCESS_KEY=
# AWS_STORAGE_BUCKET_NAME=meal-bridge-prod

# Cloudinary
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret

# Payment (Razorpay)
RAZORPAY_KEY_ID=rzp_live_key
RAZORPAY_KEY_SECRET=rzp_key_secret

# Email
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USE_TLS=True
EMAIL_HOST_USER=your-email@gmail.com
EMAIL_HOST_PASSWORD=your-app-password
ADMIN_EMAIL=admin@mealbridge.com

# Monitoring (Sentry)
SENTRY_DSN=https://your-sentry-dsn@sentry.io/project-id
```

---

## SSL/TLS Setup

### Option 1: Let's Encrypt (Recommended - Free)
```bash
# Install certbot
sudo apt-get install certbot python3-certbot-nginx -y

# Generate certificate
sudo certbot certonly --standalone \
  -d yourdomain.com \
  -d www.yourdomain.com

# Verify location
ls -la /etc/letsencrypt/live/yourdomain.com/

# Copy to nginx volume (if using Docker)
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ./ssl/cert.pem
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ./ssl/key.pem

# Auto-renewal setup
sudo crontab -e
# Add: 0 3 * * * certbot renew --quiet --post-hook "nginx -s reload"
```

### Option 2: Commercial SSL
```bash
# Copy your certificate files
sudo cp /path/to/your/cert.crt /etc/nginx/ssl/cert.pem
sudo cp /path/to/your/key.key /etc/nginx/ssl/key.pem
sudo chmod 600 /etc/nginx/ssl/key.pem
```

### Verify SSL Setup
```bash
# Test SSL configuration
sudo openssl x509 -in /etc/letsencrypt/live/yourdomain.com/fullchain.pem -text -noout

# Test with curl
curl -I https://yourdomain.com

# SSL Labs test
# Visit: https://www.ssllabs.com/ssltest/
```

---

## Monitoring & Logging

### 1. Application Logs
```bash
# Docker setup
docker-compose -f docker-compose.prod.yml logs -f backend
docker-compose -f docker-compose.prod.yml logs -f celery
docker-compose -f docker-compose.prod.yml logs -f nginx

# Manual setup
tail -f /app/logs/meal_bridge.log
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log
```

### 2. Error Tracking (Sentry)
```bash
# Create Sentry account at https://sentry.io
# Get your DSN and add to .env:
SENTRY_DSN=https://your-dsn@sentry.io/project-id

# Test Sentry integration
python manage.py shell
>>> from django.core.mail import send_mail
>>> raise Exception("Test error")
# Check Sentry dashboard
```

### 3. Performance Monitoring (New Relic - Optional)
```bash
# Install New Relic agent
pip install newrelic

# Update requirements_production.txt:
newrelic>=9.0.0

# Add to .env:
NEW_RELIC_LICENSE_KEY=your-license-key
NEW_RELIC_APP_NAME=Meal Bridge

# Run with New Relic
newrelic-admin run-program gunicorn ...
```

### 4. System Monitoring
```bash
# Install monitoring tools
sudo apt-get install htop iotop nethogs -y

# Monitor system resources
htop

# Monitor disk usage
df -h
du -sh /app/*

# Check open connections
netstat -tulpn | grep LISTEN
```

### 5. Log Rotation
```bash
# Create logrotate config
sudo nano /etc/logrotate.d/meal-bridge

# Content:
/app/logs/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 appuser appuser
    sharedscripts
    postrotate
        systemctl reload meal-bridge > /dev/null 2>&1 || true
    endscript
}

# Test it
sudo logrotate -f /etc/logrotate.d/meal-bridge
```

---

## Backup & Recovery

### 1. Automated Backups
```bash
# Make backup script executable
chmod +x scripts/backup_db.sh

# Test backup
./scripts/backup_db.sh

# Schedule daily backup at 2 AM
sudo crontab -e
0 2 * * * /app/scripts/backup_db.sh >> /var/log/meal-bridge-backup.log 2>&1
```

### 2. Manual Backup
```bash
# Backup database
pg_dump -U meal_bridge_user -d meal_bridge_db | gzip > backup.sql.gz

# Backup files
tar -czf backup-files.tar.gz /app/media /app/staticfiles

# Backup to S3 (optional)
aws s3 cp backup.sql.gz s3://meal-bridge-backups/
```

### 3. Restore from Backup
```bash
# Restore database
gunzip -c backup.sql.gz | psql -U meal_bridge_user -d meal_bridge_db

# Verify restoration
psql -U meal_bridge_user -d meal_bridge_db -c "SELECT COUNT(*) FROM core_user;"
```

---

## Scaling & Performance

### 1. Gunicorn Worker Tuning
```bash
# Calculate optimal workers: (2 × CPU_cores) + 1
# For 4 cores: (2 × 4) + 1 = 9 workers

# Update systemd service or Dockerfile:
ExecStart=/opt/venv/bin/gunicorn \
    --workers 9 \
    --worker-class sync \
    --timeout 120 ...
```

### 2. Database Optimization
```bash
# Connect to PostgreSQL
psql -U meal_bridge_user -d meal_bridge_db

-- Add indexes
CREATE INDEX idx_listing_status ON listings_foodlisting(status);
CREATE INDEX idx_listing_expiry ON listings_foodlisting(expiry_datetime);
CREATE INDEX idx_order_created ON orders_order(created_at);

-- Analyze performance
ANALYZE;
VACUUM;
```

### 3. Redis Optimization
```bash
# Check Redis memory usage
redis-cli info memory

# Set max memory policy
redis-cli CONFIG SET maxmemory-policy allkeys-lru
```

### 4. Load Balancing
```bash
# For multiple backend instances (Docker Swarm / Kubernetes)
upstream django_backend {
    least_conn;
    server backend1:8000;
    server backend2:8000;
    server backend3:8000;
    keepalive 32;
}
```

### 5. Caching Strategy
```bash
# Clear cache if needed
python manage.py shell
>>> from django.core.cache import cache
>>> cache.clear()
```

---

## Troubleshooting

### Common Issues

#### 1. Services not starting
```bash
# Check logs
docker-compose -f docker-compose.prod.yml logs -f backend

# Manual setup:
sudo systemctl status meal-bridge.service
journalctl -u meal-bridge.service -n 50

# Restart
sudo systemctl restart meal-bridge.service
```

#### 2. Database connection refused
```bash
# Check PostgreSQL is running
sudo systemctl status postgresql

# Verify credentials in .env
psql -U meal_bridge_user -d meal_bridge_db -h localhost

# Check PostgreSQL is listening
sudo ss -tulpn | grep 5432
```

#### 3. Low disk space
```bash
# Check disk usage
df -h
du -sh /app/*

# Clean Docker volumes (Docker setup)
docker system prune -a --volumes

# Clean old backups
find /backups/meal-bridge -mtime +30 -delete
```

#### 4. High memory usage
```bash
# Check what's consuming memory
htop

# Reduce Gunicorn workers
# Reduce Celery concurrency
# Increase Redis maxmemory
```

#### 5. Nginx 502 Bad Gateway
```bash
# Check if backend is running
curl http://127.0.0.1:8000

# Check Nginx logs
tail -f /var/log/nginx/error.log

# Verify socket permissions
sudo ls -la /run/gunicorn.sock
```

### Health Checks
```bash
# API health endpoint
curl https://yourdomain.com/api/health/
# Should return 200 OK

# Database connection
python manage.py dbshell << EOF
\dt
\q
EOF

# Redis connection
redis-cli ping
# Should return PONG

# Celery worker
celery -A foodsave_config inspect active
```

---

## Security Checklist

- [ ] Change all default passwords
- [ ] Update SECRET_KEY in production settings
- [ ] Set DEBUG = False
- [ ] Configure ALLOWED_HOSTS correctly
- [ ] Enable SSL/TLS with HSTS
- [ ] Configure CORS properly
- [ ] Update database credentials
- [ ] Enable Web Application Firewall (WAF)
- [ ] Setup regular backups
- [ ] Configure monitoring and alerting
- [ ] Keep dependencies updated
- [ ] Implement rate limiting
- [ ] Setup fail2ban for brute-force protection
- [ ] Regular security audits
- [ ] Incident response plan

---

## Support & Resources

- Documentation: https://mealbridge.com/docs
- GitHub Issues: https://github.com/yourusername/meal-bridge/issues
- Stack Overflow: Use tag `[meal-bridge]`
- Email Support: support@mealbridge.com

---

**Last Updated:** 2025-02
**Version:** 1.0
