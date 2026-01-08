# Fly.io Deployment Setup

## Overview
This application is configured to deploy to Fly.io using GitHub Container Registry (GHCR) for Docker images and GitHub Actions for CI/CD.

## Configuration

### Fly.io App Details
- **App name**: `chess-hotwired`
- **Region**: `iad` (Virginia, US East)
- **Platform**: Fly.io (free tier)
- **Volume**: `chess_data` (3GB) mounted at `/rails/db`
- **Memory**: 256MB (upgradeable to 512MB)

### Architecture
- **Web server**: Thruster (HTTP/2, automatic HTTPS)
- **Database**: SQLite (on persistent volume)
- **Background jobs**: Solid Queue (in-process with Puma)
- **Caching**: Solid Cache (SQLite on volume)
- **WebSockets**: Solid Cable (in-process with Puma)
- **Container Registry**: GitHub Container Registry (ghcr.io)

## Setup Instructions

### 1. GitHub Secrets Configuration

Add these secrets to your GitHub repository (Settings → Secrets and variables → Actions):

#### `RAILS_MASTER_KEY`
The Rails master key for decrypting credentials:
```bash
cat config/master.key
```
Copy the contents and add as a secret named `RAILS_MASTER_KEY`.

#### `FLY_API_TOKEN`
Generate a Fly.io deploy token:
```bash
fly tokens create deploy -x 999999h
```
Copy the token and add as a secret named `FLY_API_TOKEN`.

### 2. GitHub Personal Access Token (PAT)

Create a GitHub Personal Access Token for Fly.io to authenticate with private GHCR:

1. Go to: https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Configure the token:
   - **Note**: `Fly.io GHCR Access`
   - **Expiration**: Choose appropriate expiration (recommend 1 year)
   - **Scopes**: Select `read:packages` only
4. Click "Generate token"
5. **Copy the token immediately** (you won't see it again)

### 3. GitHub Container Registry (GHCR)

The workflow automatically publishes Docker images to GHCR. Images are tagged as:
```
ghcr.io/esmarkowski/chess-hotwired:latest
ghcr.io/esmarkowski/chess-hotwired:main
ghcr.io/esmarkowski/chess-hotwired:<sha>
```

**The package remains private** - Fly.io authenticates using the GitHub token you'll configure below.

### 4. Fly.io Secrets

Set required secrets in Fly.io:

```bash
# Rails master key for credentials
fly secrets set RAILS_MASTER_KEY=$(cat config/master.key) --app chess-hotwired

# GitHub token for private GHCR access (use PAT from step 2)
fly secrets set GITHUB_TOKEN=ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxx --app chess-hotwired
```

**Important**: Replace `ghp_xxxxx...` with your actual GitHub Personal Access Token from step 2.

This token allows Fly.io to pull Docker images from your private GitHub Container Registry.

### 4. Database Setup

On first deploy, the database will be automatically created via the `docker-entrypoint` script which runs:
```bash
./bin/rails db:prepare
```

This creates:
- `/rails/db/production.sqlite3` (main database)
- `/rails/db/cache.sqlite3` (Solid Cache)
- `/rails/db/queue.sqlite3` (Solid Queue)
- `/rails/db/cable.sqlite3` (Solid Cable)

All databases live on the persistent `chess_data` volume.

## Deployment Workflow

### Testing Deployment (Feature Branch)
For testing deployment changes before merging to main, push to the `feature/deployment` branch:
```bash
git push origin feature/deployment
```

This triggers the same deployment workflow but allows you to:
- Test deployment configuration changes safely
- Verify the build and deploy process
- Validate the app works in production environment
- Identify issues before creating a PR to main

### Production Deployment
Once deployment is verified on `feature/deployment`, merge to `main` for production:
```bash
git push origin main
```

The GitHub Actions workflow (runs on both branches):
1. Runs linters (RuboCop, Brakeman)
2. Runs tests
3. Builds Docker image with proper tagging
4. Pushes image to GHCR
5. Deploys to Fly.io using the new image

**Note**: Both branches deploy to the same `chess-hotwired` app. After successful testing, you can optionally restrict the workflow to only deploy from `main`.

### Manual Deployment
Deploy manually from local machine:
```bash
# Build and push image
docker build -t ghcr.io/esmarkowski/chess-hotwired:latest .
docker push ghcr.io/esmarkowski/chess-hotwired:latest

# Deploy to Fly.io
fly deploy --image ghcr.io/esmarkowski/chess-hotwired:latest
```

### Manual Deployment Trigger
Trigger deployment without code changes:
1. Go to Actions tab in GitHub
2. Select "Deploy to Fly.io" workflow
3. Click "Run workflow" → "Run workflow"

## Monitoring and Management

### View Logs
```bash
fly logs --app chess-hotwired
```

### SSH into Container
```bash
fly ssh console --app chess-hotwired
```

### Rails Console
```bash
fly ssh console --app chess-hotwired -C "/rails/bin/rails console"
```

### Check App Status
```bash
fly status --app chess-hotwired
```

### View Metrics
```bash
fly dashboard chess-hotwired
```

## Scaling

### Memory Upgrade (to 512MB)
If the app needs more memory:
```bash
fly scale memory 512 --app chess-hotwired
```

Then update `fly.toml`:
```toml
[[vm]]
  memory = '512mb'
```

### Multiple Instances (High Availability)
To run multiple instances (requires paid plan):
```bash
fly scale count 2 --app chess-hotwired
```

**Important**: With SQLite, you'll need to handle database replication. Consider switching to PostgreSQL for multi-instance deployments.

## Volume Management

### Backup Volume
```bash
fly volumes snapshots list chess_data --app chess-hotwired
fly volumes snapshots create chess_data --app chess-hotwired
```

### Extend Volume Size
```bash
fly volumes extend <volume-id> --size 5 --app chess-hotwired
```

## Troubleshooting

### Container Won't Start
Check logs for errors:
```bash
fly logs --app chess-hotwired
```

Common issues:
- Missing `RAILS_MASTER_KEY` secret
- Database migration failure
- Port binding issues

### Database Issues
Access the database directly:
```bash
fly ssh console --app chess-hotwired
# Inside container:
cd /rails/db
sqlite3 production.sqlite3
```

### Health Check Failures
The app uses `/up` endpoint for health checks. If failing:
```bash
fly ssh console --app chess-hotwired -C "curl http://localhost/up"
```

### Memory Issues
If hitting memory limits (256MB):
1. Check memory usage: `fly dashboard chess-hotwired`
2. Scale up to 512MB (see Scaling section)
3. Optimize database queries and caching

## Configuration Files

- **fly.toml**: Fly.io application configuration
- **.github/workflows/deploy.yml**: GitHub Actions CI/CD workflow
- **Dockerfile**: Production container image definition
- **bin/docker-entrypoint**: Database preparation on container start

## Cost Considerations

### Free Tier (Current Setup)
- 256MB RAM: Free
- 3GB Volume: Free (up to 3GB)
- Outbound data: 100GB/month free
- Certificate: Free (automatic HTTPS)

### Upgrading
- 512MB RAM: ~$2/month
- Additional volume storage: ~$0.15/GB/month
- Additional compute: Variable pricing

Monitor usage: https://fly.io/dashboard/personal/billing

## Security Notes

1. **Secrets Management**: Never commit `config/master.key` or sensitive data
2. **HTTPS**: Automatic HTTPS with Let's Encrypt certificates
3. **Database Encryption**: Volume is encrypted at rest
4. **Container Security**: Runs as non-root user (uid 1000)
5. **Environment Isolation**: Production credentials only in Fly.io secrets

## Support Resources

- Fly.io Docs: https://fly.io/docs/
- Community Forum: https://community.fly.io/
- Rails on Fly.io: https://fly.io/docs/rails/
- GitHub Actions: https://docs.github.com/en/actions
