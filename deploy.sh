#!/bin/bash

# Set project ID
PROJECT_ID="gem-dados"
SERVICE_NAME="gem-voluntariado"
REGION="us-central1"

echo "Deploying $SERVICE_NAME to project $PROJECT_ID..."

# Build the container image using Cloud Build
echo "Building container image..."
# Use Artifact Registry (assuming repo 'gem-repo' exists)
IMAGE_URI="us-central1-docker.pkg.dev/$PROJECT_ID/gem-repo/$SERVICE_NAME"
gcloud builds submit --tag $IMAGE_URI

if [ $? -ne 0 ]; then
    echo "Build failed."
    exit 1
fi

# Deploy to Cloud Run
echo "Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
    --image $IMAGE_URI \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --port 80 \
    --memory 256Mi \
    --cpu 1 \
    --min-instances 0 \
    --max-instances 1

if [ $? -eq 0 ]; then
    echo "Deployment successful!"
else
    echo "Deployment failed."
fi
