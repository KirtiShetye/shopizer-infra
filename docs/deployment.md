# Deployment Guide

## Prerequisites

### System Requirements
- macOS (Apple Silicon or Intel)
- 8GB RAM minimum
- 20GB free disk space

### Software Requirements
```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Colima and Docker
brew install colima docker docker-compose
```

## Deployment Steps

### 1. Start Colima

```bash
# Start Colima with 2 CPUs and 4GB RAM
colima start --cpu 2 --memory 4

# Verify Docker is working
docker ps
```

### 2. Clone Repository

```bash
cd ~/Desktop
git clone https://github.com/KirtiShetye/shopizer-infra.git
cd shopizer-infra
```

### 3. Deploy Application

```bash
# Make deploy script executable
chmod +x scripts/deploy.sh

# Run deployment
./scripts/deploy.sh
```

The script will:
1. Pull latest Docker images from ghcr.io
2. Stop existing containers
3. Start new containers
4. Wait for backend to be ready
5. Display status

### 4. Verify Deployment

```bash
# Check container status
docker-compose ps

# View logs
docker-compose logs -f

# Check backend health
curl http://localhost:8080/actuator/health

# Check frontend
curl http://localhost:3000
```

### 5. Access Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8080
- **Swagger UI**: http://localhost:8080/swagger-ui.html

## Configuration

### Environment Variables

Edit `docker-compose.yml` to customize:

```yaml
environment:
  - SPRING_PROFILES_ACTIVE=default
  - mailSender.protocol=smtp
  - mailSender.host=localhost
  - mailSender.port=25
```

### Ports

Default ports:
- Backend: 8080
- Frontend: 3000

To change ports, edit `docker-compose.yml`:

```yaml
ports:
  - "9090:8080"  # Map host 9090 to container 8080
```

## Management Commands

### View Logs

```bash
# All logs
docker-compose logs -f

# Backend only
docker logs -f shopizer-backend

# Frontend only
docker logs -f shopizer-frontend
```

### Restart Services

```bash
# Restart all
docker-compose restart

# Restart backend only
docker-compose restart backend

# Restart frontend only
docker-compose restart frontend
```

### Stop Services

```bash
# Stop all containers
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

### Update to Latest Version

```bash
# Pull latest images
docker-compose pull

# Restart with new images
docker-compose up -d
```

## Troubleshooting

### Backend Not Starting

```bash
# Check logs
docker logs shopizer-backend

# Common issues:
# - Database initialization (wait 3-5 minutes)
# - Port already in use (stop other services)
# - Memory issues (increase Colima memory)
```

### Frontend Not Loading

```bash
# Check if backend is ready
curl http://localhost:8080/actuator/health

# Check frontend logs
docker logs shopizer-frontend

# Verify nginx is running
docker exec shopizer-frontend ps aux | grep nginx
```

### Products Not Showing

```bash
# Check if product scripts ran
docker logs shopizer-backend | grep "Products added"

# Manually add products
docker exec -it shopizer-backend /app/add-sample-product.sh
docker exec -it shopizer-backend /app/add-electronics-products.sh
```

### Colima Issues

```bash
# Check Colima status
colima status

# Restart Colima
colima stop
colima start --cpu 2 --memory 4

# Reset Colima (WARNING: deletes all containers)
colima delete
colima start --cpu 2 --memory 4
```

## CI/CD Pipeline

### Triggering Builds

Backend builds trigger on:
- Push to `3.2.7` branch
- Changes to `sm-**/**`, `pom.xml`, `Dockerfile`, `docker-entrypoint.sh`, `add-*.sh`

Frontend builds trigger on:
- Push to `main` branch
- Changes to `src/**`, `public/**`, `package.json`, `Dockerfile`

### Monitoring Builds

- Backend: https://github.com/KirtiShetye/shopizer/actions
- Frontend: https://github.com/KirtiShetye/shopizer-shop-reactjs/actions

### Accessing Artifacts

#### Via GitHub UI
1. Go to Actions tab
2. Click on workflow run
3. Download artifacts from bottom of page

#### Via Script
```bash
# Backend
./download-run-backend.sh <GITHUB_TOKEN> <RUN_ID>

# Frontend
./download-run-frontend.sh <GITHUB_TOKEN> <RUN_ID>
```

## Production Deployment

### AWS Elastic Beanstalk

```bash
# Install EB CLI
pip install awsebcli

# Initialize
eb init -p docker shopizer

# Create environment
eb create shopizer-prod

# Deploy
eb deploy
```

### Docker Swarm

```bash
# Initialize swarm
docker swarm init

# Deploy stack
docker stack deploy -c docker-compose.yml shopizer
```

### Kubernetes

```bash
# Create deployment
kubectl create deployment shopizer-backend --image=ghcr.io/kirtishetye/shopizer-backend:latest
kubectl create deployment shopizer-frontend --image=ghcr.io/kirtishetye/shopizer-frontend:latest

# Expose services
kubectl expose deployment shopizer-backend --port=8080 --type=LoadBalancer
kubectl expose deployment shopizer-frontend --port=80 --type=LoadBalancer
```

## Backup and Recovery

### Database Backup

```bash
# Export H2 database
docker exec shopizer-backend java -cp /app/shopizer.jar org.h2.tools.Script \
  -url jdbc:h2:~/SALESMANAGER -user sa -script backup.sql

# Copy to host
docker cp shopizer-backend:/app/backup.sql ./backup.sql
```

### Restore Database

```bash
# Copy backup to container
docker cp backup.sql shopizer-backend:/app/

# Restore
docker exec shopizer-backend java -cp /app/shopizer.jar org.h2.tools.RunScript \
  -url jdbc:h2:~/SALESMANAGER -user sa -script /app/backup.sql
```

## Performance Tuning

### Increase Memory

```yaml
# docker-compose.yml
services:
  backend:
    environment:
      - JAVA_OPTS=-Xmx2g -Xms1g
```

### Enable Caching

```yaml
services:
  backend:
    environment:
      - spring.cache.type=redis
      - spring.redis.host=redis
```

### Scale Services

```bash
# Scale backend to 3 instances
docker-compose up -d --scale backend=3
```

## Monitoring

### Health Checks

```bash
# Backend health
curl http://localhost:8080/actuator/health

# Frontend health
curl http://localhost:3000
```

### Metrics

```bash
# Backend metrics
curl http://localhost:8080/actuator/metrics

# Prometheus format
curl http://localhost:8080/actuator/prometheus
```

## Security

### HTTPS Setup

```yaml
# docker-compose.yml
services:
  frontend:
    volumes:
      - ./ssl:/etc/nginx/ssl
    environment:
      - NGINX_SSL_CERT=/etc/nginx/ssl/cert.pem
      - NGINX_SSL_KEY=/etc/nginx/ssl/key.pem
```

### Secrets Management

```bash
# Use Docker secrets
echo "db_password" | docker secret create db_password -

# Reference in compose
services:
  backend:
    secrets:
      - db_password
```
