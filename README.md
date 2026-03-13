# Shopizer Infrastructure

Infrastructure as Code and documentation for Shopizer e-commerce platform with "Save for Later" wishlist feature.

## 📁 Repository Structure

```
shopizer-infra/
├── docker/                    # Docker configurations
│   ├── backend/              # Backend Dockerfile
│   └── frontend/             # Frontend Dockerfile
├── docs/                     # Documentation
│   ├── architecture.md       # System architecture
│   ├── deployment.md         # Deployment guide
│   └── wishlist-feature.md   # Wishlist feature documentation
├── scripts/                  # Deployment scripts
└── README.md                 # This file
```

## 🚀 Features

### Save for Later (Wishlist)
- Move cart items to wishlist with one click
- Heart icon button in cart
- Only visible for authenticated users
- Automatic page reload after action
- Backend API integration

### CI/CD Pipeline
- **Backend**: Java/Spring Boot with Maven
- **Frontend**: React with npm
- **Container Registry**: GitHub Container Registry (ghcr.io)
- **Runtime**: Colima (Docker on macOS)

## 🏗️ Architecture

- **Backend**: Spring Boot 2.5.12, Java 11, H2 Database
- **Frontend**: React, Redux, Nginx
- **Deployment**: Docker Compose on Colima
- **CI/CD**: GitHub Actions

## 📦 Docker Images

- `ghcr.io/kirtishetye/shopizer-backend:latest`
- `ghcr.io/kirtishetye/shopizer-frontend:latest`

## 🔧 Quick Start

### Prerequisites
- Colima installed: `brew install colima docker docker-compose`
- GitHub token with package read permissions

### Deploy

```bash
# Start Colima
colima start --cpu 2 --memory 4

# Clone and deploy
git clone https://github.com/KirtiShetye/shopizer-infra.git
cd shopizer-infra
./scripts/deploy.sh
```

### Access
- Frontend: http://localhost:3000
- Backend: http://localhost:8080
- API Docs: http://localhost:8080/swagger-ui.html

## 📚 Documentation

- [Architecture Diagram](docs/architecture.md)
- [Deployment Guide](docs/deployment.md)
- [Wishlist Feature](docs/wishlist-feature.md)

## 🔗 Related Repositories

- [Backend](https://github.com/KirtiShetye/shopizer)
- [Frontend](https://github.com/KirtiShetye/shopizer-shop-reactjs)

## 📝 License

MIT
