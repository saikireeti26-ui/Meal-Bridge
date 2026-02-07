# Meal Bridge - Quick Production Deployment Guide

## 🚀 5-Minute Docker Deployment

This is the fastest way to deploy Meal Bridge to production.

### Prerequisites
- Docker & Docker Compose installed
- Valid domain name (e.g., mealbridge.com)
- SSL certificate (Let's Encrypt - free)
- 2GB+ RAM, 20GB+ disk space

### Step 1: Clone & Configure
```bash
# Clone the repository
git clone https://github.com/yourusername/meal-bridge.git
cd meal-bridge

# Copy environment template
cp .env.example .env

# Edit environment variables
nano .env
# Required values to change:
# - SECRET_KEY: Run: python3 -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'
# - ALLOWED_HOSTS: yourdomain.com,www.yourdomain.com
# - DB_PASSWORD: Generate secure password
# - CLOUDINARY_*: Add your Cloudinary credentials
# - RAZORPAY_*: Add your Razorpay keys
# - EMAIL_*: Configure SMTP settings
```

### Step 2: Setup SSL Certificate
```bash
# Using Let's Encrypt (free)
sudo apt-get install certbot -y

# Generate certificate
sudo certbot certonly --standalone \
  -d yourdomain.com \
  -d www.yourdomain.com

# Copy to project directory
mkdir -p ssl
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ssl/key.pem
sudo chown $USER:$USER ssl/*
```

### Step 3: Start Services
```bash
# Build and start all containers
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d

# Check status
docker-compose -f docker-compose.prod.yml ps

# View logs
docker-compose -f docker-compose.prod.yml logs -f backend
```

### Step 4: Initialize Database
```bash
# Run migrations
docker-compose -f docker-compose.prod.yml exec backend \
  python Meal\ Bridge/Food/manage.py migrate

# Create superuser (admin account)
docker-compose -f docker-compose.prod.yml exec backend \
  python Meal\ Bridge/Food/manage.py createsuperuser

# Collect static files
docker-compose -f docker-compose.prod.yml exec backend \
  python Meal\ Bridge/Food/manage.py collectstatic --noinput
```

### Step 5: Verify Deployment
```bash
# Check health endpoint
curl https://yourdomain.com/api/health/
# Should return: {"status": "healthy", "service": "Meal Bridge API", "version": "1.0.0"}

# Check admin panel
# Visit: https://yourdomain.com/admin/
# Login with superuser credentials

# Check frontend
# Visit: https://yourdomain.com/
```

---

## 📊 Service Endpoints After Deployment

| Service | URL | Purpose |
|---------|-----|---------|
| **API** | https://yourdomain.com/api/ | REST API endpoints |
| **Admin** | https://yourdomain.com/admin/ | Django admin panel |
| **Frontend** | https://yourdomain.com/ | User interface |
| **Health** | https://yourdomain.com/api/health/ | Health check |
| **Swagger** | https://yourdomain.com/swagger/ | API documentation |

---

## 🛠️ Common Operations

### View Logs
```bash
# Backend logs
docker-compose -f docker-compose.prod.yml logs -f backend

# Celery worker logs
docker-compose -f docker-compose.prod.yml logs -f celery

# Nginx logs
docker-compose -f docker-compose.prod.yml logs -f nginx
```

### Database Backup
```bash
# Manual backup
docker-compose -f docker-compose.prod.yml exec db \
  pg_dump -U meal_bridge_user meal_bridge_db | gzip > backup.sql.gz

# Restore from backup
gunzip -c backup.sql.gz | docker-compose -f docker-compose.prod.yml exec -T db \
  psql -U meal_bridge_user meal_bridge_db
```

### Update Application
```bash
# Pull latest code
git pull origin main

# Rebuild and restart
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d

# Run migrations
docker-compose -f docker-compose.prod.yml exec backend \
  python Meal\ Bridge/Food/manage.py migrate
```

### Scale Workers
```bash
# Edit docker-compose.prod.yml
# Change GUNICORN_WORKERS: 4 to higher number

# Restart backend
docker-compose -f docker-compose.prod.yml restart backend
```

---

## 🔒 Security Checklist

- [ ] Change SECRET_KEY in production
- [ ] Update ALLOWED_HOSTS to your domain
- [ ] Set DEBUG = False
- [ ] Configure SSL certificate
- [ ] Update database password
- [ ] Update email credentials
- [ ] Configure Cloudinary keys
- [ ] Enable CORS properly
- [ ] Setup automated backups
- [ ] Configure monitoring (Sentry)

---

## 📈 Monitoring

### Setup Sentry (Error Tracking)
```bash
# 1. Create account at https://sentry.io
# 2. Create new project
# 3. Copy DSN
# 4. Add to .env:
SENTRY_DSN=https://your-dsn@sentry.io/project-id

# 5. Restart backend
docker-compose -f docker-compose.prod.yml restart backend
```

### Basic Health Monitoring
```bash
# Create cron job for health checks
crontab -e

# Add this line:
*/5 * * * * curl -f https://yourdomain.com/api/health/ > /dev/null 2>&1 || echo "API is down!" | mail -s "Alert: Meal Bridge API Down" admin@example.com
```

---

## 🆘 Troubleshooting

### Services won't start
```bash
# Check logs
docker-compose -f docker-compose.prod.yml logs -f

# Check resource usage
docker stats

# Restart everything
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml up -d
```

### Database connection errors
```bash
# Check PostgreSQL is healthy
docker-compose -f docker-compose.prod.yml exec db \
  pg_isready -U meal_bridge_user

# Check database exists
docker-compose -f docker-compose.prod.yml exec db \
  psql -U meal_bridge_user -l
```

### Port already in use
```bash
# Find process using port
sudo lsof -i :80  # for port 80
sudo lsof -i :443 # for port 443

# Kill process
sudo kill -9 <PID>

# Or change port in docker-compose.prod.yml
```

### SSL certificate errors
```bash
# Verify certificate
sudo openssl x509 -in ssl/cert.pem -text -noout

# Check expiration
sudo certbot certificates

# Renew certificate
sudo certbot renew
```

---

## 📞 Support

- **Documentation**: See [DEPLOYMENT.md](DEPLOYMENT.md)
- **Monitoring**: See [MONITORING.md](MONITORING.md)
- **Issues**: https://github.com/yourusername/meal-bridge/issues
- **Email**: support@mealbridge.com

---

## Next Steps

1. **Setup CI/CD**: Configure GitHub Actions for automated deployments
2. **Setup Backups**: Enable automated daily backups to S3
3. **Setup Monitoring**: Configure Sentry + Grafana for monitoring
4. **Setup Scaling**: Configure auto-scaling for high traffic
5. **Setup CDN**: Use CloudFront/Cloudflare for faster content delivery

---

**Happy deploying! 🎉**
