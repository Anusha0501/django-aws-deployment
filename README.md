# Django REST API - Production Deployment on AWS

A production-ready Django REST API deployed on AWS using Docker, GitHub Actions CI/CD, and Terraform for infrastructure as code.

## 📋 Project Overview

This project demonstrates deploying a Django REST API to production on AWS. It includes Docker containerization, PostgreSQL database, GitHub Actions CI/CD pipeline, and AWS infrastructure management using Terraform.

## 🏗️ Architecture

```
┌─────────────┐
│   GitHub    │
│  Repository │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ GitHub      │
│ Actions     │
│ (CI/CD)     │
└──────┬──────┘
       │
       ├─────────────┐
       │             │
       ▼             ▼
┌──────────┐  ┌──────────┐
│ Docker   │  │   AWS    │
│  Hub     │  │  ECS     │
└──────────┘  └────┬─────┘
                   │
       ┌───────────┼───────────┐
       │           │           │
       ▼           ▼           ▼
┌──────────┐ ┌──────────┐ ┌──────────┐
│   EC2    │ │   RDS    │ │   ELB    │
│ (ECS)    │ │ (Postgres)│ │ (Load    │
│          │ │          │ │ Balancer)│
└──────────┘ └──────────┘ └──────────┘
```

## ✨ Features

### Application
- Django REST API with JWT authentication
- Book and Review management
- PostgreSQL database
- Swagger/OpenAPI documentation
- WhiteNoise for static files
- Gunicorn production server

### DevOps
- Docker containerization
- Docker Compose for local development
- GitHub Actions CI/CD pipeline
- Automated testing
- Automated deployment

### AWS Infrastructure
- ECS Fargate for container orchestration
- RDS PostgreSQL for managed database
- Application Load Balancer
- Terraform for infrastructure as code
- CloudWatch logging
- VPC with public subnets

## 🛠 Tech Stack

**Backend:**
- Django 5.0.1
- Django REST Framework 3.14.0
- PostgreSQL 15
- Gunicorn 21.2.0
- WhiteNoise 6.6.0

**DevOps:**
- Docker
- Docker Compose
- GitHub Actions
- Terraform

**AWS:**
- ECS Fargate
- RDS PostgreSQL
- Application Load Balancer
- VPC
- CloudWatch

## 📁 Project Structure

```
django-aws-deployment/
├── config/                    # Django configuration
│   ├── __init__.py
│   ├── asgi.py
│   ├── wsgi.py
│   ├── settings.py
│   └── urls.py
├── books/                     # Books app
│   ├── __init__.py
│   ├── apps.py
│   ├── models.py
│   ├── serializers.py
│   ├── views.py
│   ├── urls.py
│   └── admin.py
├── users/                     # Users app
│   ├── __init__.py
│   ├── apps.py
│   ├── models.py
│   ├── serializers.py
│   ├── views.py
│   ├── urls.py
│   └── admin.py
├── .github/workflows/         # GitHub Actions
│   └── deploy.yml
├── terraform/                 # Terraform configurations
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── Dockerfile                 # Docker image definition
├── docker-compose.yml         # Local development
├── docker-compose.prod.yml    # Production
├── ecs-task-definition.json   # ECS task definition
├── nginx.conf                 # Nginx configuration
├── awsdeploy.sh              # Deployment script
├── entrypoint.sh             # Container entrypoint
├── manage.py                 # Django management script
├── requirements.txt          # Python dependencies
├── .env.example             # Environment variables template
├── .gitignore               # Git ignore rules
└── README.md                # This file
```

## 🚀 Local Development

### Prerequisites

- Docker and Docker Compose
- Python 3.10+ (optional, for local development)
- Git

### Setup

1. Clone the repository:
```bash
git clone https://github.com/Anusha0501/django-aws-deployment.git
cd django-aws-deployment
```

2. Create environment file:
```bash
cp .env.example .env
```

3. Edit `.env` with your configuration:
```bash
SECRET_KEY=your-secret-key-here
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1
DB_NAME=django_api
DB_USER=django_user
DB_PASSWORD=your_password
DB_HOST=db
DB_PORT=5432
```

4. Run with Docker Compose:
```bash
docker-compose up --build
```

The API will be available at `http://localhost:8000`

### Running Migrations

```bash
docker-compose exec web python manage.py makemigrations
docker-compose exec web python manage.py migrate
```

### Creating Superuser

```bash
docker-compose exec web python manage.py createsuperuser
```

## ☁️ AWS Deployment

### Prerequisites

- AWS Account
- Docker Hub account
- GitHub account
- Terraform installed (for infrastructure deployment)

### Step 1: Configure GitHub Secrets

Add the following secrets to your GitHub repository:

- `DOCKER_USERNAME`: Your Docker Hub username
- `DOCKER_PASSWORD`: Your Docker Hub password
- `AWS_HOST`: EC2 instance IP (if using EC2)
- `AWS_USER`: EC2 username (if using EC2)
- `AWS_SSH_KEY`: SSH private key (if using EC2)

### Step 2: Deploy Infrastructure with Terraform

```bash
cd terraform
terraform init
terraform plan -var="db_password=your_password" -var="secret_key=your_secret_key"
terraform apply -var="db_password=your_password" -var="secret_key=your_secret_key"
```

### Step 3: Push to GitHub

Push your code to the main branch. GitHub Actions will automatically:
1. Run tests
2. Build Docker image
3. Push to Docker Hub
4. Deploy to AWS

### Step 4: Access Your Application

After deployment, access your application at the Load Balancer DNS name:

```
http://your-load-balancer-dns.amazonaws.com
```

### Manual Deployment

For manual deployment to EC2:

```bash
chmod +x awsdeploy.sh
./awsdeploy.sh
```

## 📊 API Endpoints

### Authentication
- `POST /api/auth/register/` - Register new user
- `POST /api/auth/login/` - Login and get JWT token
- `GET /api/auth/profile/` - Get user profile
- `PUT /api/auth/profile/` - Update user profile
- `GET /api/auth/dashboard/` - User dashboard

### Books
- `GET /api/books/books/` - List all books
- `POST /api/books/books/` - Create new book
- `GET /api/books/books/{id}/` - Get book details
- `PUT /api/books/books/{id}/` - Update book
- `DELETE /api/books/books/{id}/` - Delete book
- `GET /api/books/books/{id}/reviews/` - Get book reviews

### Reviews
- `GET /api/auth/reviews/` - List reviews
- `POST /api/auth/reviews/` - Create review
- `PUT /api/auth/reviews/{id}/` - Update review
- `DELETE /api/auth/reviews/{id}/` - Delete review

### Documentation
- `GET /swagger/` - Swagger UI
- `GET /redoc/` - ReDoc
- `GET /swagger.json` - OpenAPI JSON

## 🔧 Configuration

### Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `SECRET_KEY` | Django secret key | Yes |
| `DEBUG` | Debug mode | Yes |
| `ALLOWED_HOSTS` | Allowed hosts | Yes |
| `DB_ENGINE` | Database engine | Yes |
| `DB_NAME` | Database name | Yes |
| `DB_USER` | Database user | Yes |
| `DB_PASSWORD` | Database password | Yes |
| `DB_HOST` | Database host | Yes |
| `DB_PORT` | Database port | Yes |
| `JWT_SECRET_KEY` | JWT secret key | Yes |

## 📈 Monitoring

### CloudWatch Logs

View logs in AWS CloudWatch:
```
Log Group: /ecs/django-api
```

### Application Logs

Logs are stored in `/var/log/django/app.log` inside the container.

## 🔒 Security Best Practices

1. **Never commit `.env` file** - Use GitHub Secrets for sensitive data
2. **Use strong secrets** - Generate random SECRET_KEY and JWT_SECRET_KEY
3. **Enable HTTPS** - Use ACM certificates for production
4. **Restrict database access** - Use security groups and VPC
5. **Regular updates** - Keep dependencies updated
6. **Monitor logs** - Set up CloudWatch alarms
7. **Backup database** - Enable automated backups in RDS
8. **Use IAM roles** - Avoid access keys where possible

## 🚀 Scaling

### Horizontal Scaling

Increase ECS service desired count:
```terraform
resource "aws_ecs_service" "main" {
  desired_count = 4  # Increase from 2
  # ...
}
```

### Vertical Scaling

Increase task CPU and memory:
```terraform
resource "aws_ecs_task_definition" "main" {
  cpu    = 512   # Increase from 256
  memory = 1024  # Increase from 512
  # ...
}
```

## 🎓 Key Concepts Learned

1. **Docker Containerization** - Packaging applications for deployment
2. **CI/CD Pipelines** - Automating build, test, and deployment
3. **AWS Services** - ECS, RDS, ELB, VPC
4. **Infrastructure as Code** - Terraform for AWS resources
5. **Production Configuration** - Gunicorn, WhiteNoise, PostgreSQL
6. **Load Balancing** - Distributing traffic across instances
7. **Container Orchestration** - ECS Fargate
8. **Monitoring & Logging** - CloudWatch integration
9. **Security Best Practices** - Secrets management, VPC isolation
10. **Scalability** - Horizontal and vertical scaling strategies

## 📝 Notes

- This project uses PostgreSQL instead of SQLite for production
- Static files are served using WhiteNoise
- Gunicorn is used as the production WSGI server
- The application is deployed on ECS Fargate for serverless container management
- Infrastructure is managed using Terraform for reproducibility
- GitHub Actions automates the entire CI/CD pipeline

## 🔗 Live Demo

**Deployed Application:** [Your Live Demo Link Here]

**Swagger Documentation:** [Your Swagger Link Here]

## 🤝 Contributing

This is a learning project. Feel free to fork and enhance it!

## 📄 License

This project is for educational purposes.

## 👤 Author

Anusha - Python Developer Student

---

**Live on AWS! ☁️**
