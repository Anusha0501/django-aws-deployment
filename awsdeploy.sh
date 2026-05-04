#!/bin/bash

# AWS Deployment Script
# This script deploys the Django API to AWS using Docker

set -e

echo "Starting AWS Deployment..."

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
else
    echo "Error: .env file not found"
    exit 1
fi

# Build Docker image
echo "Building Docker image..."
docker build -t $DOCKER_USERNAME/django-api:latest .

# Push to Docker Hub
echo "Pushing to Docker Hub..."
docker push $DOCKER_USERNAME/django-api:latest

# Deploy to AWS (requires SSH access to EC2)
if [ -n "$AWS_HOST" ] && [ -n "$AWS_USER" ] && [ -n "$AWS_SSH_KEY" ]; then
    echo "Deploying to AWS..."
    ssh -i $AWS_SSH_KEY $AWS_USER@$AWS_HOST << 'ENDSSH'
        cd /app
        docker-compose -f docker-compose.prod.yml pull
        docker-compose -f docker-compose.prod.yml down
        docker-compose -f docker-compose.prod.yml up -d
        docker system prune -f
ENDSSH
    echo "Deployment completed successfully!"
else
    echo "AWS credentials not configured. Skipping remote deployment."
fi
