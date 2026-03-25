# Set project ID
$PROJECT_ID = "gem-dados"
$SERVICE_NAME = "gem-voluntariado"
$REGION = "us-central1"

Write-Host "Deploying $SERVICE_NAME to project $PROJECT_ID..."

# Build the container image using Cloud Build
Write-Host "Building container image..."
# Use Artifact Registry (assuming repo 'gem-repo' exists, created by setup script)
$IMAGE_URI = "us-central1-docker.pkg.dev/$PROJECT_ID/gem-repo/$SERVICE_NAME"
gcloud builds submit --tag $IMAGE_URI

if ($LASTEXITCODE -ne 0) {
    Write-Error "Build failed."
    exit $LASTEXITCODE
}

# Deploy to Cloud Run with Cost Optimizations
Write-Host "Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME `
    --image $IMAGE_URI `
    --platform managed `
    --region $REGION `
    --allow-unauthenticated `
    --port 80 `
    --memory 256Mi `
    --cpu 1 `
    --min-instances 0 `
    --max-instances 1

if ($LASTEXITCODE -eq 0) {
    Write-Host "Deployment successful!"
} else {
    Write-Error "Deployment failed."
}
