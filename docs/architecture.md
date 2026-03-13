# Shopizer Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         GitHub Actions                          │
│  ┌──────────────────────┐      ┌──────────────────────┐        │
│  │   Backend CI/CD      │      │   Frontend CI/CD     │        │
│  │  - Build JAR         │      │  - Build React       │        │
│  │  - Run Tests         │      │  - Create Bundle     │        │
│  │  - Build Docker      │      │  - Build Docker      │        │
│  │  - Push to ghcr.io   │      │  - Push to ghcr.io   │        │
│  └──────────┬───────────┘      └──────────┬───────────┘        │
└─────────────┼──────────────────────────────┼────────────────────┘
              │                              │
              ▼                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              GitHub Container Registry (ghcr.io)                │
│  ┌──────────────────────┐      ┌──────────────────────┐        │
│  │ shopizer-backend     │      │ shopizer-frontend    │        │
│  │ :latest, :sha        │      │ :latest, :sha        │        │
│  └──────────────────────┘      └──────────────────────┘        │
└─────────────────────────────────────────────────────────────────┘
              │                              │
              │         docker pull          │
              ▼                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Colima (Docker Runtime)                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    Docker Compose                        │  │
│  │  ┌────────────────────┐      ┌────────────────────┐     │  │
│  │  │  Backend Container │      │ Frontend Container │     │  │
│  │  │  - Java 11         │      │ - Nginx            │     │  │
│  │  │  - Spring Boot     │◄─────┤ - React App        │     │  │
│  │  │  - H2 Database     │      │ - Port 3000→80     │     │  │
│  │  │  - Port 8080       │      └────────────────────┘     │  │
│  │  │  - Auto-add        │                                 │  │
│  │  │    products        │                                 │  │
│  │  └────────────────────┘                                 │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
              │                              │
              ▼                              ▼
         localhost:8080               localhost:3000
```

## Component Details

### Backend (Spring Boot)
- **Framework**: Spring Boot 2.5.12
- **Java Version**: 11 (Eclipse Temurin)
- **Database**: H2 (embedded)
- **API**: REST with Swagger documentation
- **Features**:
  - Product management
  - Shopping cart
  - Wishlist (Save for Later)
  - User authentication

### Frontend (React)
- **Framework**: React with Redux
- **Server**: Nginx
- **Features**:
  - Product catalog
  - Shopping cart with wishlist integration
  - User authentication
  - Responsive design

### CI/CD Pipeline

#### Backend Pipeline
```yaml
Trigger: Push to 3.2.7 branch
Steps:
  1. Checkout code
  2. Setup JDK 11
  3. Build with Maven
  4. Run tests
  5. Package JAR
  6. Upload artifact
  7. Build Docker image
  8. Push to ghcr.io
```

#### Frontend Pipeline
```yaml
Trigger: Push to main branch
Steps:
  1. Checkout code
  2. Setup Node.js 16
  3. Install dependencies
  4. Build React app
  5. Create archive
  6. Upload artifact
  7. Build Docker image
  8. Push to ghcr.io
```

## Data Flow: Save for Later Feature

```
┌──────────┐
│  User    │
└────┬─────┘
     │ 1. Click heart icon in cart
     ▼
┌──────────────────┐
│  React Frontend  │
│  - cartActions   │
└────┬─────────────┘
     │ 2. POST /api/v1/cart/{code}/product/{id}/save-for-later
     ▼
┌──────────────────────────┐
│  Spring Boot Backend     │
│  - ShoppingCartApi       │
└────┬─────────────────────┘
     │ 3. Call facade
     ▼
┌──────────────────────────┐
│  ShoppingCartFacadeImpl  │
│  - removeShoppingCartItem│
│  - wishlistService.add   │
└────┬─────────────────────┘
     │ 4. Update database
     ▼
┌──────────────────────────┐
│  H2 Database             │
│  - Remove from cart      │
│  - Add to wishlist       │
└────┬─────────────────────┘
     │ 5. Return updated cart
     ▼
┌──────────────────┐
│  React Frontend  │
│  - Reload page   │
│  - Show toast    │
└──────────────────┘
```

## Deployment Architecture

### Local Development (Colima)
- Colima provides Docker runtime on macOS
- Docker Compose orchestrates containers
- Volumes for persistent data
- Network bridge for inter-container communication

### Production Considerations
- Use managed database (PostgreSQL/MySQL)
- Add Redis for caching
- Load balancer for scaling
- CDN for static assets
- Kubernetes for orchestration
- Monitoring (Prometheus/Grafana)
- Logging (ELK stack)

## Security

- HTTPS/TLS in production
- Environment variables for secrets
- JWT for authentication
- CORS configuration
- Input validation
- SQL injection prevention (JPA)
- XSS protection

## Scalability

- Horizontal scaling with load balancer
- Database replication
- Caching layer
- CDN for static content
- Microservices architecture (future)
