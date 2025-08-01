# Hugo Site Deployment Guide

This guide explains how to deploy your Hugo site to a MinIO bucket using the provided pipelines and scripts.

## Prerequisites

1. **Hugo** - Install Hugo on your system
   - Visit: https://gohugo.io/installation/

2. **MinIO Client (mc)** - Install MinIO Client for local deployment
   - Visit: https://min.io/docs/minio/linux/reference/minio-mc.html
   - Or install with: `brew install minio/stable/mc`

3. **MinIO Bucket** - Create a MinIO bucket for hosting your site
   - The bucket should be configured for static website hosting

## MinIO Bucket Setup

1. Create a MinIO bucket in your MinIO server
2. Enable static website hosting on the bucket
3. Configure the bucket policy for public read access
4. Set the index document to `index.html`
5. Set the error document to `404.html` (if you have one)

### Example MinIO Bucket Policy

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::your-bucket-name/*"
        }
    ]
}
```

## Deployment Methods

### 1. Local Deployment

Use the provided script to build and deploy locally:

```bash
# Set your MinIO configuration
export MINIO_BUCKET_NAME=your-bucket-name
export MINIO_ENDPOINT=https://your-minio-server:9000
export MINIO_ACCESS_KEY_ID=your-access-key
export MINIO_SECRET_ACCESS_KEY=your-secret-key
export MINIO_TARGET_DIR=your-target-directory  # Optional

# Run the deployment script
./deploy-s3.sh
```

### 2. GitHub Actions Deployment

The workflow will automatically deploy to MinIO when you push to the `main` branch.

**Required Secrets:**
- `VAULT_ROLE_ID` - Vault AppRole role ID for authentication
- `VAULT_SECRET_ID` - Vault AppRole secret ID for authentication
- `MINIO_ENDPOINT` - Your MinIO server endpoint
- `MINIO_BUCKET_NAME` - Your MinIO bucket name
- `MINIO_TARGET_DIR` - Target directory within the bucket (optional)

**Vault Secrets (automatically retrieved):**
- `minio_access_key` - Stored in `kvv2/data/portainer`
- `minio_secret_key` - Stored in `kvv2/data/portainer`

### 3. Gitea Actions Deployment

The workflow will automatically deploy to MinIO when you push to the `main` branch.

**Required Secrets:**
- `VAULT_ROLE_ID` - Vault AppRole role ID for authentication
- `VAULT_SECRET_ID` - Vault AppRole secret ID for authentication
- `MINIO_ENDPOINT` - Your MinIO server endpoint
- `MINIO_BUCKET_NAME` - Your MinIO bucket name
- `MINIO_TARGET_DIR` - Target directory within the bucket (optional)

**Vault Secrets (automatically retrieved):**
- `minio_access_key` - Stored in `kvv2/data/portainer`
- `minio_secret_key` - Stored in `kvv2/data/portainer`

## Vault Setup

### For CI/CD Deployment

The workflows use HashiCorp Vault to securely retrieve MinIO credentials. This approach is more secure than storing secrets directly in repository settings.

1. **Vault Configuration:**
   - Ensure your Vault server is accessible at `https://vault.management.artemis.directory`
   - Create an AppRole for CI/CD authentication
   - Configure the AppRole to access `kvv2/data/portainer` secrets

2. **Required Vault Secrets:**
   ```bash
   # Store MinIO credentials in Vault
   vault kv put kvv2/data/portainer \
     minio_access_key="your-minio-access-key" \
     minio_secret_key="your-minio-secret-key" \
     portainer_api_key="your-portainer-api-key"
   ```

3. **Repository Secrets:**
   - `VAULT_ROLE_ID` - The AppRole role ID
   - `VAULT_SECRET_ID` - The AppRole secret ID

## MinIO Credentials Setup

### For Local Deployment

1. Install MinIO Client (mc)
2. Configure credentials:
   ```bash
   mc alias set my-minio https://your-minio-server:9000 your-access-key your-secret-key
   ```
3. Test the connection:
   ```bash
   mc ls my-minio
   ```

### For CI/CD Deployment

Add the following secrets to your repository:

- Go to your repository settings
- Navigate to Secrets and variables → Actions
- Add the required secrets mentioned above

## Deployment Features

The deployment uses the MinIO action which provides:

- **Automatic sync** - Uploads all files from the `public` directory
- **Delete option** - Removes old files that are no longer in the build
- **Overwrite** - Ensures the latest version is always deployed

## Troubleshooting

### Common Issues

1. **MinIO credentials not configured**
   - Run `mc alias set my-minio https://your-server:9000 your-key your-secret`
   - Or set environment variables: `MINIO_ACCESS_KEY_ID`, `MINIO_SECRET_ACCESS_KEY`

2. **MinIO bucket not found**
   - Verify the bucket name is correct
   - Ensure the bucket exists on your MinIO server

3. **Permission denied**
   - Check that your MinIO credentials have bucket write permissions
   - Verify the bucket policy allows public read access

4. **Build fails**
   - Check that Hugo is installed and working
   - Verify all required dependencies are installed

### Useful Commands

```bash
# Test MinIO connection
mc ls my-minio

# List MinIO buckets
mc ls my-minio

# Check bucket contents
mc ls my-minio/your-bucket-name

# Test local build
./build.sh
```

## Website URL

After deployment, your site will be available at your MinIO server's static website hosting URL. The exact URL depends on your MinIO server configuration. 