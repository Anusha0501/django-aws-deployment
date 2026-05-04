# Architecture Documentation

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         User                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                  Application Load Balancer                  │
│                        (ALB)                                │
└────────┬────────────────────────────────────────┬──────────┘
         │                                        │
         ▼                                        ▼
┌──────────────────┐                    ┌──────────────────┐
│   ECS Task 1     │                    │   ECS Task 2     │
│  (Django API)    │                    │  (Django API)    │
│  - Gunicorn      │                    │  - Gunicorn      │
│  - Django        │                    │  - Django        │
│  - WhiteNoise    │                    │  - WhiteNoise    │
└────────┬─────────┘                    └────────┬─────────┘
         │                                        │
         └──────────────┬─────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                    Amazon RDS PostgreSQL                      │
│              - Managed Database Service                      │
│              - Automated Backups                             │
│              - Multi-AZ Deployment                          │
└─────────────────────────────────────────────────────────────┘
```

## Infrastructure Components

### 1. Virtual Private Cloud (VPC)
- **CIDR Block**: 10.0.0.0/16
- **Subnets**: 2 public subnets across availability zones
- **Internet Gateway**: Enables internet access
- **Route Tables**: Routes traffic to internet gateway

### 2. ECS Fargate
- **Cluster**: django-api-cluster
- **Task Definition**: django-api-task
- **Service**: django-api-service
- **Desired Count**: 2 tasks (for high availability)
- **CPU**: 256 vCPU
- **Memory**: 512 MB per task

### 3. RDS PostgreSQL
- **Instance Class**: db.t3.micro
- **Storage**: 20 GB
- **Engine**: PostgreSQL 15.4
- **Multi-AZ**: No (can be enabled for production)
- **Backups**: Automated daily backups

### 4. Application Load Balancer
- **Type**: Application Load Balancer
- **Target Group**: django-api-tg
- **Health Check**: /swagger/ endpoint
- **Protocol**: HTTP (HTTPS can be added with ACM)

### 5. Security Groups
- **ECS Security Group**: Allows port 8000 from anywhere
- **RDS Security Group**: Allows port 5432 from ECS
- **Load Balancer Security Group**: Allows port 80 from anywhere

## Data Flow

### Request Flow
1. User sends HTTP request to Load Balancer
2. Load Balancer routes to healthy ECS task
3. Django application processes request
4. Application queries PostgreSQL database if needed
5. Response sent back through Load Balancer to user

### Deployment Flow
1. Developer pushes code to GitHub
2. GitHub Actions triggers on push to main
3. Actions run tests
4. Actions build Docker image
5. Actions push image to Docker Hub
6. Actions deploy to AWS ECS
7. ECS pulls new image and updates tasks
8. Load Balancer health checks verify new deployment
9. Traffic gradually shifts to new version

## Security Architecture

### Network Security
- **VPC Isolation**: Resources isolated in private network
- **Security Groups**: Firewall rules at instance level
- **Public Subnets**: Only necessary resources exposed

### Application Security
- **JWT Authentication**: Token-based authentication
- **HTTPS**: Can be enabled with ACM certificates
- **Secrets Management**: Environment variables for sensitive data
- **CORS**: Configured for specific origins

### Data Security
- **RDS Encryption**: At-rest encryption available
- **SSL/TLS**: In-transit encryption for database connections
- **Backups**: Automated daily backups with retention

## Scalability

### Horizontal Scaling
- Increase ECS desired count
- Auto-scaling can be configured based on CPU/memory
- Load Balancer distributes traffic across tasks

### Vertical Scaling
- Increase ECS task CPU/memory
- Upgrade RDS instance class
- Increase RDS storage

## High Availability

### Components
- **Multi-AZ**: Deploy across multiple availability zones
- **Load Balancer**: Distributes traffic across healthy instances
- **Health Checks**: Automatic detection of unhealthy instances
- **Auto Recovery**: ECS automatically replaces failed tasks

### Disaster Recovery
- **RDS Backups**: Point-in-time recovery (PITR)
- **Multi-AZ RDS**: Can be enabled for production
- **Infrastructure as Code**: Quick recovery with Terraform

## Monitoring & Logging

### CloudWatch
- **Log Groups**: /ecs/django-api
- **Metrics**: CPU, memory, network
- **Alarms**: Can be configured for alerts

### Application Logs
- **Location**: /var/log/django/app.log
- **Format**: Structured JSON logs
- **Retention**: 7 days (configurable)

## Cost Optimization

### Current Configuration
- **ECS Fargate**: ~$15/month (256 vCPU, 512 MB, 2 tasks)
- **RDS t3.micro**: ~$15/month
- **Load Balancer**: ~$20/month
- **Data Transfer**: Varies by traffic
- **Total**: ~$50-60/month

### Cost Saving Strategies
- Use Reserved Instances for long-running workloads
- Auto-scaling to scale down during low traffic
- Spot Instances for non-critical workloads
- Optimize database storage and instance size

## Deployment Strategies

### Blue-Green Deployment
- Current version (Blue) continues serving traffic
- New version (Green) deployed alongside
- Load Balancer gradually shifts traffic
- Instant rollback if issues detected

### Rolling Update
- ECS gradually replaces old tasks with new ones
- Maintains availability during deployment
- Health checks ensure only healthy tasks receive traffic

## CI/CD Pipeline

### Stages
1. **Test**: Run unit tests and integration tests
2. **Build**: Build Docker image
3. **Push**: Push image to Docker Hub
4. **Deploy**: Deploy to AWS ECS

### Triggers
- Push to main branch
- Pull request to main branch

### Rollback
- Manual rollback by redeploying previous image tag
- ECS maintains previous task definitions

## Environment Variables

### Required Variables
- `SECRET_KEY`: Django secret key
- `DB_NAME`: Database name
- `DB_USER`: Database username
- `DB_PASSWORD`: Database password
- `DB_HOST`: Database endpoint
- `DB_PORT`: Database port
- `ALLOWED_HOSTS`: Comma-separated list of allowed hosts

### AWS-Specific Variables
- `AWS_REGION`: AWS region
- `AWS_ACCESS_KEY_ID`: AWS access key (for Terraform)
- `AWS_SECRET_ACCESS_KEY`: AWS secret key (for Terraform)

## Future Enhancements

1. **HTTPS/SSL**: Add ACM certificate for HTTPS
2. **Auto-scaling**: Configure ECS auto-scaling
3. **Multi-AZ**: Enable Multi-AZ for RDS
4. **CDN**: Add CloudFront for static assets
5. **Caching**: Add ElastiCache for Redis
6. **Monitoring**: Add Prometheus/Grafana
7. **Alerting**: Configure CloudWatch alarms
8. **WAF**: Add Web Application Firewall
9. **CI/CD**: Add staging environment
10. **GitOps**: Implement GitOps with ArgoCD
