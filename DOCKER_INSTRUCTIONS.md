# Docker Instructions for PetTrack

This document explains how to build Docker images for the PetTrack application and push them to Docker Hub.

## Prerequisites

1. [Docker](https://docs.docker.com/get-docker/) installed on your system
2. [Docker Compose](https://docs.docker.com/compose/install/) installed on your system
3. Docker Hub account (username: `23bd1a0519`)
4. Login to Docker Hub from your terminal:
   ```
   docker login -u 23bd1a0519
   ```

## Building and Pushing Docker Images

### Option 1: Using Docker Compose

1. Navigate to the project root directory:
   ```
   cd "c:\Users\krish\OneDrive\Documents\04 Project files\3-1\app\pettrack-V1.0.1\pettrack"
   ```

2. Build the images using Docker Compose:
   ```
   docker-compose build
   ```

3. Tag the images for Docker Hub:
   ```
   docker tag pettrack_backend 23bd1a0519/pettrack-backend:latest
   docker tag pettrack_frontend 23bd1a0519/pettrack-frontend:latest
   ```

4. Push the images to Docker Hub:
   ```
   docker push 23bd1a0519/pettrack-backend:latest
   docker push 23bd1a0519/pettrack-frontend:latest
   ```

### Option 2: Building Individual Images

#### Backend Image

1. Navigate to the backend directory:
   ```
   cd "c:\Users\krish\OneDrive\Documents\04 Project files\3-1\app\pettrack-V1.0.1\pettrack\backend"
   ```

2. Build the backend image:
   ```
   docker build -t 23bd1a0519/pettrack-backend:latest .
   ```

3. Push the backend image to Docker Hub:
   ```
   docker push 23bd1a0519/pettrack-backend:latest
   ```

#### Frontend Image

1. Navigate to the project root directory:
   ```
   cd "c:\Users\krish\OneDrive\Documents\04 Project files\3-1\app\pettrack-V1.0.1\pettrack"
   ```

2. Build the frontend image:
   ```
   docker build -t 23bd1a0519/pettrack-frontend:latest -f Dockerfile.web .
   ```

3. Push the frontend image to Docker Hub:
   ```
   docker push 23bd1a0519/pettrack-frontend:latest
   ```

## Running the Docker Images

After building and pushing the images, you can run them using:

```
docker-compose up
```

This will start both the backend and frontend services. The backend will be accessible at http://localhost:3000 and the frontend at http://localhost:80.

## Environment Variables

Ensure that your `config.env` file in the backend directory contains all the required environment variables:

- `PORT`: The port on which the server will run (default: 3000)
- `MONGODB_URI`: Connection string for MongoDB
- `MAX_FILE_SIZE`: Maximum file size for uploads (default: 10MB)
- Firebase configuration variables:
  - `FIREBASE_PROJECT_ID`
  - `FIREBASE_PRIVATE_KEY_ID`
  - `FIREBASE_PRIVATE_KEY`
  - `FIREBASE_CLIENT_EMAIL`
  - `FIREBASE_CLIENT_ID`
  - `FIREBASE_AUTH_URI`
  - `FIREBASE_TOKEN_URI`
  - `FIREBASE_AUTH_PROVIDER_X509_CERT_URL`
  - `FIREBASE_CLIENT_X509_CERT_URL`
  - `FIREBASE_STORAGE_BUCKET`