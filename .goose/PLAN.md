# Deployment Plan: Chess Rails App with Kamal on Fly.io

**Created:** January 8, 2026  
**Updated:** January 8, 2026 - Switched to Fly.io  
**Branch:** feature/deployment  
**Goal:** Deploy Rails 8.1.1 chess application using Kamal to Fly.io (free tier)

---

## 1. Problem Statement

Deploy the chess Rails application (Rails 8.1.1) using Kamal to Fly.io that:
- Utilizes Fly.io free tier (extremely low usage expected)
- Supports Docker containers via Kamal alongside Fly.io's native tooling
- Provides persistent volumes for SQLite databases (primary, cache, queue, cable)
- Handles WebSocket connections for ActionCable/Solid Cable with IPv6 support
- Supports the Solid* stack (Solid Cache, Solid Queue, Solid Cable) without Redis
- Serves the application reliably with automatic SSL/TLS encryption via Fly.io

The application currently has:
- Kamal gem installed with basic `config/deploy.yml` template
- Dockerfile configured for production deployment
- SQLite for all persistence (4 databases: primary, cache, queue, cable)
- Propshaft + Tailwind CSS for assets
- ActionCable via Solid Cable for real-time game moves
- Solid Queue running in-Puma for background jobs
- Thruster as HTTP/2 proxy server

**Note:** Fly.io can be managed via both Kamal (`deploy.yml`) and Fly CLI (`fly.toml`). Both configurations will coexist.

---

## 2. Assumptions & Constraints

### Assumptions
- Extremely low usage expected (free tier should suffice)
- Single VM deployment is acceptable for initial launch
- SQLite performance is sufficient for expected concurrent users (low volume)
- GitHub Container Registry can be used for free image storage
- Domain name either already owned or can use Fly.io's subdomain (app-name.fly.dev)
- Deploying from local machine using Kamal (not CI/CD initially)
- Fly.io CLI will be installed alongside Kamal for initial setup and troubleshooting
- IPv6 connectivity is available (Fly.io is IPv6-first)

### Constraints
- **Budget:** Must use free tier or stay under ~$3/month (if 512MB RAM upgrade needed)
- **Free Tier Limits:** 3 shared-cpu-1x VMs (256MB RAM each), 3GB persistent volume storage, 160GB outbound transfer
- **RAM:** 256MB may be tight for Rails app; might need to upgrade to 512MB (~$2-3/month)
- **Storage:** Need persistent volumes for SQLite files - volumes must be explicitly created and mounted
- **WebSockets:** Must support HTTP upgrade for ActionCable connections (Fly.io handles this)
- **Architecture:** x86_64/amd64 (Fly.io supports both x86 and ARM)
- **No Redis:** Cannot use Redis-dependent hosting features (using Solid* stack)
- **Single container:** Running web + jobs in same Puma process initially
- **Volume Pinning:** Fly.io volumes are pinned to specific regions/hosts (no automatic replication)

### Open Questions
1. Expected concurrent user load and game volume? (affects RAM sizing - 256MB vs 512MB)
2. Do you have a domain name, or should we use Fly.io subdomain (app-name.fly.dev)?
3. Preference for Fly.io region? (Closest to users for best latency)
4. App name preference for Fly.io? (will become app-name.fly.dev)
5. Need for automated backups, or manual acceptable initially?

---

## 3. High-Level Approach / Architecture Options

### **Option A: Fly.io (RECOMMENDED)**

**Configuration:** Single VM on free tier with persistent volume for SQLite

**Pros:**
- **Free tier covers expected usage:** 3 shared-cpu-1x VMs (256MB RAM), 160GB outbound transfer/month
- **Automatic SSL/TLS:** Free certificates, auto-renewal, no configuration needed
- **Global anycast network:** Fast edge routing, excellent for low-latency
- **Docker-native:** Perfect for Kamal deployment workflow
- **Fly.io CLI + Kamal:** Can use both tools together (fly.toml + deploy.yml)
- **IPv6-first:** Modern networking stack with IPv4 fallback
- **Automatic health checks:** Built-in monitoring and health check support
- **Zero egress costs** on free tier up to 160GB/month (sufficient for low usage)
- **Fast deployments:** Optimized for container deployments
- **No credit card required** for free tier experimentation
- **Can easily upgrade:** If usage grows, can bump to 512MB RAM for ~$2-3/month

**Cons:**
- **256MB RAM may be tight** for Rails + SQLite + Solid Queue (might need 512MB upgrade)
- **Persistent volumes are regional:** Pinned to single host, no automatic replication (backups needed)
- **Free tier limits:** Need to monitor usage; easy to exceed if traffic spikes
- **Learning curve:** Dual tooling (Kamal + Fly CLI) requires understanding both
- **Volume management:** Must explicitly create and configure persistent volumes for SQLite
- **Potential billing surprises:** Must monitor to stay on free tier

**Best for:** Low-traffic Rails apps with stateful SQLite, modern deployment workflow, free hosting

---

### **Option B: Hetzner Cloud VPS**

**Configuration:** Single VPS (CX22 shared vCPU)

**Pros:**
- Good price/performance ratio: CX22 €4.39/month (~$4.75), 2 vCPUs, 4GB RAM, 40GB SSD
- Predictable, fixed pricing - no surprises
- More RAM headroom for SQLite operations
- Full root access, traditional VPS experience
- Simple volume persistence (just disk storage)
- European data centers with excellent network

**Cons:**
- **Not free** - costs $5/month vs Fly.io free tier
- Manual server provisioning and security setup
- Must configure SSL manually (Let's Encrypt via Kamal)
- More traditional infrastructure management required
- Overkill for extremely low usage

**Best for:** Apps needing predictable costs and more resources than free tiers offer

---

### **Option C: Oracle Cloud Free Tier**

**Configuration:** ARM-based Ampere A1 Compute (always free)

**Pros:**
- Completely free forever (not a trial): 4 ARM cores + 24GB RAM, 200GB block storage
- Very generous specs for $0
- Always-free eligibility doesn't expire

**Cons:**
- **ARM64 architecture:** Must cross-compile Docker images (slower builds, complexity)
- Oracle Cloud interface is confusing
- Free tier availability varies by region
- Account approval process can be strict
- More complex setup than Fly.io

**Best for:** Zero-cost deployment with patience for ARM architecture challenges

---

### **Option D: DigitalOcean / Render / Railway** (Not Recommended)

**Why Not Recommended:**
- **DigitalOcean:** $6/month minimum, 1GB RAM insufficient (would need $12/month 2GB droplet)
- **Render:** Free tier spins down after 15min inactivity (unacceptable for real-time chess)
- **Railway:** Free tier removed, $5 minimum + usage billing (more expensive than Fly.io)

---

### **RECOMMENDATION: Fly.io Free Tier (with 512MB upgrade if needed)**

**Justification:**
- Best match for "extremely low usage" requirement
- Free tier should cover expected traffic
- Automatic SSL, health checks, global edge network included
- Modern, Docker-native platform perfect for Kamal workflow
- Can start on 256MB, bump to 512MB (~$2-3/month) if needed
- Much simpler than Oracle Cloud ARM setup
- Better than paying $5/month for Hetzner when usage is extremely low
- Persistent volumes work well for SQLite with proper configuration
- Easy to scale up if app gains traction

**If free tier proves insufficient:** Can upgrade RAM incrementally or switch to Hetzner Cloud

**If budget absolutely must stay at $0 forever:** Oracle Cloud ARM instance (with ARM complexity trade-offs)

---

## 4. Major Workstreams / Epics

### **Epic 1: Fly.io Setup & Initial Configuration**
**Objective:** Install Fly.io CLI and create application on Fly.io platform

**Key Activities:**
- Install Fly.io CLI: `brew install flyctl` (macOS) or curl install script
- Authenticate: `fly auth login`
- Create Fly.io app: `fly apps create chess-your-name` (or preferred name)
- Choose primary region: `fly regions list` (e.g., `ord` for Chicago, `iad` for Virginia, `fra` for Frankfurt)
- Create persistent volume for SQLite: `fly volumes create chess_data --size 3 --region <region>`
- Generate `fly.toml` configuration file: `fly launch --no-deploy` (will detect Rails app)
- Configure `fly.toml`:
  - Set volume mount: `/rails/db` 
  - Configure health checks for Rails `/up` endpoint
  - Set HTTP service port and handlers
  - Configure environment variables (if needed)
- Note: `fly.toml` will coexist with Kamal's `deploy.yml` - both needed

**Outcome:** Fly.io app created with persistent volume ready for SQLite databases

**Dependencies:** None (starting point)

---

### **Epic 2: Docker Registry Setup**
**Objective:** Configure GitHub Container Registry for Kamal to push/pull images

**Key Activities:**
- Create GitHub Personal Access Token with `write:packages` and `read:packages` permissions
- Test local Docker login to GHCR: `docker login ghcr.io -u <username>`
- Update `.kamal/secrets` with registry credentials (KAMAL_REGISTRY_PASSWORD)
- Configure `config/deploy.yml` registry section with `ghcr.io/<username>/chess`
- Note: Fly.io can pull from GHCR (no need to use Fly.io's private registry)

**Outcome:** Ability to push Docker images to GHCR for deployment via Kamal

**Dependencies:** Epic 1 (Fly.io app name for config)

---

### **Epic 3: Kamal Configuration for Fly.io**
**Objective:** Configure Kamal specifically for Fly.io deployment (different from traditional VPS)

**Key Activities:**
- Update `config/deploy.yml`:
  - Set service name to match Fly.io app name
  - Configure Fly.io VM as target (use Fly.io's internal DNS or IPv6 address)
  - Set up volume mapping for SQLite persistence: `/rails/db` -> volume mount point
  - Configure proxy settings (Fly.io handles SSL, may not need Thruster proxy config in Kamal)
  - Set environment variables: `SOLID_QUEUE_IN_PUMA=true`, `RAILS_ENV=production`
  - Configure SSH-less deployment (Fly.io uses `fly ssh` instead of standard SSH)
  - OR: Use Fly.io's API/tooling for deployment instead of SSH-based Kamal commands
- Create `.kamal/secrets` file with:
  - `RAILS_MASTER_KEY` (from config/master.key)
  - `KAMAL_REGISTRY_PASSWORD` (GHCR token)
- Alternative approach: Consider if Kamal or `fly deploy` is better primary tool
  - **Recommended:** Use `fly deploy` for deployments, Kamal for specific operations
  - Kamal may be more complex with Fly.io's SSH proxy and networking
- Test configuration: `kamal config` to validate (or `fly deploy --build-only` to test build)

**Outcome:** Complete deployment configuration (fly.toml + deploy.yml or just fly.toml)

**Dependencies:** Epic 1 (Fly.io app created), Epic 2 (registry configured)

**Note:** May simplify to primarily use `fly deploy` instead of Kamal for actual deployments

---

### **Epic 4: Production Environment Configuration**
**Objective:** Configure Rails production settings for Fly.io deployment

**Key Activities:**
- Update `config/environments/production.rb`:
  - Enable `config.assume_ssl = true` and `config.force_ssl = true` (Fly.io provides SSL)
  - Set `config.hosts` to include Fly.io domain (`app-name.fly.dev` or custom domain)
  - Configure `config.action_mailer.default_url_options` with production host
- Update `config/database.yml` if needed (default should work with volume mount)
- Verify `SOLID_QUEUE_IN_PUMA=true` in deployment env vars
- Review Dockerfile:
  - Confirm RUBY_VERSION matches `.ruby-version`
  - Verify base image supports x86_64 (or ARM if Fly.io region uses ARM)
- Configure Fly.io-specific settings in `fly.toml`:
  - Internal port (3000 for Rails/Puma)
  - HTTP service on port 80/443 with Fly.io's edge SSL
  - Health check path: `/up`
  - Concurrency limits and auto-stop configuration
- Consider RAM allocation: Start with 256MB, upgrade to 512MB if OOM errors occur

**Outcome:** Rails app configured for production deployment with Fly.io SSL and health checks

**Dependencies:** Epic 3 (knowing final domain/SSL setup)

---

### **Epic 5: Secrets & Credentials Management**
**Objective:** Secure all secrets and credentials for production using Fly.io secrets

**Key Activities:**
- Verify `config/master.key` exists locally (DO NOT commit)
- Set Fly.io secrets using CLI:
  ```bash
  fly secrets set RAILS_MASTER_KEY=$(cat config/master.key)
  ```
- Set registry credentials if needed:
  ```bash
  fly secrets set KAMAL_REGISTRY_PASSWORD=<github_token>
  ```
- List secrets to verify: `fly secrets list`
- Document that secrets are managed via Fly.io CLI, not in git or deploy.yml
- For Kamal operations, create `.kamal/secrets` file:
  ```bash
  RAILS_MASTER_KEY=$(cat config/master.key)
  KAMAL_REGISTRY_PASSWORD=<github_token>
  ```
- Add `.kamal/secrets` to `.gitignore` (should already be there)
- Use `bin/rails credentials:edit` to add any API keys (if needed for future)
- Document secret management process for team

**Outcome:** All secrets securely managed via Fly.io secrets and not committed to git

**Dependencies:** Epic 1 (Fly.io app created), Epic 3 (deployment config structure)

---

### **Epic 6: Initial Deployment**
**Objective:** Successfully deploy application to Fly.io for the first time

**Key Activities:**
- Choose deployment approach:
  - **Option A (Recommended):** Use `fly deploy` for primary deployments
  - **Option B:** Use Kamal with Fly.io SSH proxy: `kamal setup && kamal deploy`
- Deploy via Fly.io CLI (recommended):
  ```bash
  fly deploy
  ```
  - This will: Build Docker image, push to Fly.io registry, deploy to VM, run migrations
- OR deploy via Kamal (if configured):
  ```bash
  kamal setup  # Initialize server
  kamal deploy # Build, push, deploy
  ```
- Verify deployment:
  - Check logs: `fly logs` or `kamal app logs`
  - Test HTTP connection: `curl https://app-name.fly.dev`
  - Verify volume mounted: `fly ssh console` and check `/rails/db`
  - Verify database persistence: Create test data, redeploy, verify data still exists
  - Test WebSocket connections (ActionCable via Fly.io's HTTP upgrade support)
  - Create test game and verify real-time moves work
- Monitor memory usage: `fly vm status` - if seeing OOM, upgrade to 512MB:
  ```bash
  fly scale memory 512
  ```
- Troubleshoot common issues:
  - Volume mounting problems (check fly.toml mounts section)
  - Health check failures (verify `/up` endpoint works)
  - Memory issues (upgrade to 512MB if needed)
  - Database migration failures (check logs, may need to run manually)
  - Asset serving issues (verify asset compilation in Dockerfile)

**Outcome:** Chess app running in production on Fly.io, accessible via HTTPS with auto SSL

**Dependencies:** All previous epics

---

### **Epic 7: SSL/TLS & Custom Domain Configuration** (Optional)
**Objective:** Configure custom domain with Fly.io's automatic SSL (optional - Fly.io subdomain has SSL by default)

**Key Activities:**
- **Note:** Fly.io automatically provides SSL for `app-name.fly.dev` - no setup needed
- For custom domain (optional):
  - Add custom domain to Fly.io: `fly certs add yourdomain.com`
  - Fly.io will provide DNS records (AAAA for IPv6, A for IPv4, or CNAME)
  - Update DNS records at your domain registrar
  - Wait for DNS propagation and SSL certificate issuance (automatic via Let's Encrypt)
  - Verify SSL: `fly certs show yourdomain.com`
  - Update `config.hosts` in production.rb to include custom domain
- No need to manually configure Let's Encrypt - Fly.io handles everything
- SSL certificates auto-renew - no maintenance required
- Verify WebSockets work over WSS (secure WebSocket) on custom domain

**Outcome:** Production app accessible via custom domain with automatic SSL (or using Fly.io subdomain with built-in SSL)

**Dependencies:** Epic 6 (working deployment), domain name (optional)

---

### **Epic 8: Monitoring & Operational Setup**
**Objective:** Set up basic monitoring and operational procedures for Fly.io

**Key Activities:**
- Configure Fly.io built-in monitoring:
  - View metrics in dashboard: `fly dashboard`
  - Set up health check monitoring (already configured in fly.toml)
  - Monitor volume usage: `fly volumes list`
- Set up external uptime monitoring (optional):
  - UptimeRobot free tier pointing to `https://app-name.fly.dev/up`
  - Or use Fly.io's built-in health checks and notifications
- Document deployment commands:
  - `fly deploy` - full deploy with build
  - `fly deploy --strategy immediate` - deploy without waiting for health checks
  - `fly releases` - view deployment history
  - `fly releases rollback` - rollback to previous version
  - `fly logs` - view application logs in real-time
  - `fly ssh console` - SSH into running VM
  - `fly ssh console -C "bin/rails console"` - production Rails console
- Create backup script for SQLite databases:
  ```bash
  # SSH into VM and create backup
  fly ssh console -C "tar -czf /rails/storage/backup-$(date +%F).tar.gz /rails/db/*.sqlite3"
  
  # Download backup (alternative approach: use fly sftp)
  fly ssh sftp get /rails/storage/backup-$(date +%F).tar.gz
  ```
- Set up weekly backup reminder (manual process or automated cron on local machine)
- Document VM management:
  - `fly vm status` - check VM health and resource usage
  - `fly scale memory 512` - upgrade RAM if 256MB insufficient
  - `fly scale count 2` - scale to multiple VMs (will cost more, volume is single-region)
- Monitor free tier usage:
  - `fly billing show` - check current month's usage
  - Watch for approaching 160GB outbound transfer limit

**Outcome:** Operational readiness for ongoing maintenance and monitoring

**Dependencies:** Epic 6 or 7 (deployed app)

---

## 5. Risks & Open Questions

### **Technical Risks**

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| 256MB RAM insufficient for Rails app | OOM crashes, app unavailable | High | Start with 256MB, monitor memory usage, upgrade to 512MB (~$2-3/month) if needed; optimize Puma workers |
| Volume persistence issues | Data loss | Low | Fly.io volumes are persistent; test early with redeployments; implement regular backups |
| Free tier outbound transfer exceeded | Unexpected charges | Low | Monitor usage via `fly billing show`; 160GB/month should be sufficient for extremely low usage |
| SQLite file locking under concurrent load | App errors, slow queries | Medium | Expected low usage should minimize risk; Solid* stack handles locking; monitor if traffic grows |
| WebSocket connection drops | Game state sync issues | Medium | Solid Cable handles reconnection; Fly.io supports HTTP upgrades; test thoroughly |
| Fly.io volume pinned to single region | No automatic replication | High | Accept risk for low-value app; implement backup script; document restore process |
| Health check failures preventing deployment | Stuck deployments | Medium | Properly configure `/up` endpoint; test health checks locally; use `--strategy immediate` if needed |
| Kamal + Fly.io tooling conflicts | Deployment complexity | Medium | Prefer `fly deploy` over Kamal for simplicity; use Kamal only if needed for specific features |

### **Operational Risks**

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| Exceeding free tier limits | Surprise charges | Medium | Monitor usage closely; set up billing alerts in Fly.io dashboard; keep traffic extremely low |
| Volume disk space exhaustion | DB corruption, crash | Medium | Monitor volume usage with `fly volumes list`; 3GB should be sufficient; implement log rotation |
| Accidental data deletion | Lose game history | Medium | Implement backup script and test restore process; document runbook for recovery |
| Deployment mistakes | Broken production app | Medium | Use `fly releases rollback`; test critical paths after each deploy; monitor logs |
| IPv6-only connectivity issues | Some users can't access | Low | Fly.io provides IPv4 fallback; most users support IPv6; consider paid plan if IPv4 critical |
| Fly.io service outages | App unavailable | Low | Fly.io has good uptime; accept risk for free tier; can migrate to paid plan or other provider if needed |

### **Open Questions for User**

1. **Fly.io App Name:** What should the Fly.io app be named? (will become `app-name.fly.dev`)

2. **Preferred Region:** Where should the app be deployed?
   - US East: `iad` (Ashburn, VA), `ewr` (Newark, NJ), `ord` (Chicago)
   - US West: `sjc` (San Jose, CA), `lax` (Los Angeles)
   - Europe: `fra` (Frankfurt), `ams` (Amsterdam), `lhr` (London)
   - Other: See `fly regions list` for all options
   - Choose closest to expected user base for best latency

3. **Custom Domain:** Do you own a domain for production?
   - If not, can use Fly.io subdomain (app-name.fly.dev) with automatic SSL
   - Custom domain optional, easy to add later

4. **GitHub Username:** What's your GitHub username for GHCR path (`ghcr.io/username/chess`)?

5. **Memory Allocation:** Start with 256MB (free) or go straight to 512MB (~$2-3/month)?
   - Recommendation: Start with 256MB, upgrade if you see OOM errors

6. **Backup Strategy:** Preferred backup approach?
   - Option A: Manual weekly backups via `fly ssh` + local download
   - Option B: Automated script to download backups periodically
   - Option C: No backups initially (acceptable for low-value/learning project)

7. **Deployment Tool Preference:**
   - Option A (Recommended): Use `fly deploy` as primary deployment tool (simpler)
   - Option B: Use Kamal as primary tool (more complex with Fly.io, but consistent with Kamal workflow)
   - Option C: Use both interchangeably (most flexible but requires understanding both)

---

## 6. Infrastructure Requirements

### **Recommended Configuration: Fly.io Free Tier (with potential 512MB upgrade)**

**VM Specs (Free Tier):**
- **VM Type:** shared-cpu-1x
- **CPU:** Shared x86_64 vCPU (burstable)
- **RAM:** 256MB (free) - **likely need to upgrade to 512MB (~$2-3/month)**
- **Storage:** Persistent volume, 3GB (free tier includes 3GB total)
- **Transfer:** 160GB outbound/month included (sufficient for extremely low usage)
- **Location:** User's choice (e.g., `ord` for Chicago, `iad` for Ashburn, `fra` for Frankfurt)
- **IPv6:** Native IPv6 with IPv4 fallback
- **Cost:** $0/month (free tier) or ~$2-3/month if upgrading to 512MB RAM

**Storage Layout:**
- **Persistent Volume:** 3GB mounted at `/rails/db` for SQLite databases
  - production.sqlite3 (primary database): ~100-500MB expected
  - cache.sqlite3 (Solid Cache): ~50-200MB
  - queue.sqlite3 (Solid Queue): ~10-50MB
  - cable.sqlite3 (Solid Cable): ~10-50MB
  - Free space buffer: ~2GB remaining
- **Ephemeral Container Storage:** For application code, gems, assets (recreated on each deploy)
  - Docker image layers: ~1-2GB
  - Rails app code: ~50-100MB
  - Compiled assets: ~10-50MB
  - Note: Only `/rails/db` volume persists across deployments

**Networking:**
- **Inbound:** Fly.io edge handles all inbound traffic, automatic SSL/TLS
- **Ports:**
  - Container exposes port 3000 (Puma/Thruster)
  - Fly.io edge terminates SSL and proxies to container
  - WebSocket upgrades supported for ActionCable
- **Outbound:** Unlimited (counted toward 160GB transfer limit)
- **IPv6:** Primary connectivity, IPv4 fallback available
- **Firewall:** Fly.io handles edge firewall, no manual configuration needed

**Software Requirements:**
- **Container:** Docker image built from project Dockerfile
- **Runtime:** Ruby 3.x, Rails 8.1.1
- **Database:** SQLite 3.x (included in container)
- **Proxy:** Thruster (included in Rails 8.1 for HTTP/2)
- **Background Jobs:** Solid Queue (in-Puma)

**Fly.io-Specific Requirements:**
- `fly.toml` configuration file in project root
- Persistent volume created via `fly volumes create`
- Volume mount configured in `fly.toml`: `destination = "/rails/db"`
- Health check endpoint: `/up` (Rails 8.1 default)

---

### **Alternative: Upgrade to 512MB RAM**

If 256MB proves insufficient (OOM errors, slow performance):

**Upgraded Specs:**
- **RAM:** 512MB (instead of 256MB)
- **Cost:** ~$2-3/month (first VM free, pay for RAM upgrade)
- **Command:** `fly scale memory 512`
- **Everything else:** Same as free tier

**When to Upgrade:**
- Seeing OOM (Out of Memory) errors in logs
- App becomes unresponsive under light load
- Health checks failing due to memory pressure
- Better safe than sorry if budget allows $2-3/month

---

### **Free Tier Limits Summary**

| Resource | Free Tier Limit | Expected Usage | Buffer |
|----------|----------------|----------------|--------|
| VMs | 3 shared-cpu-1x (256MB each) | 1 VM | Plenty |
| Persistent Storage | 3GB total | 1GB (databases) | 2GB free |
| Outbound Transfer | 160GB/month | ~5-10GB/month (low usage) | Comfortable |
| RAM per VM | 256MB | 200-250MB (tight) | May need upgrade |

**Cost Monitoring:**
- Check usage: `fly billing show`
- Set up billing alerts in Fly.io dashboard
- Should stay at $0/month if usage remains extremely low (or ~$2-3/month with 512MB RAM)

---

## 7. Deployment Workflow (Steady State)

### **Standard Deployment Process (Using Fly.io CLI - Recommended)**

```bash
# 1. Ensure you're on latest main branch
git checkout main
git pull origin main

# 2. Run tests locally (optional but recommended)
bin/rspec
bin/rubocop
bin/brakeman

# 3. Deploy to Fly.io
fly deploy

# 4. Monitor deployment
fly logs -f

# 5. Verify health
curl https://app-name.fly.dev/up

# 6. Test critical flows
# - Open app in browser: https://app-name.fly.dev
# - Create/join game
# - Make moves, verify real-time updates work
```

### **Alternative: Deployment via Kamal** (if configured)

```bash
# 1-2. Same as above (git checkout, run tests)

# 3. Deploy via Kamal
kamal deploy

# 4. Monitor deployment
kamal app logs -f

# 5-6. Same verification steps
```

### **Rollback Process**

```bash
# Using Fly.io CLI (recommended)
fly releases rollback

# View release history
fly releases

# Rollback to specific version
fly releases rollback <version_number>

# OR using Kamal (if configured)
kamal rollback
kamal rollback --version 20260108-120000
```

### **Common Operations**

**Using Fly.io CLI (Recommended):**

```bash
# View logs
fly logs -f

# Access Rails console
fly ssh console -C "bin/rails console"

# Access database console
fly ssh console -C "bin/rails dbconsole"

# SSH into VM
fly ssh console

# Restart app
fly apps restart

# Check app status and metrics
fly status
fly vm status

# Run database migrations (without full deploy)
fly ssh console -C "bin/rails db:migrate"

# Scale memory if needed
fly scale memory 512

# Check volume usage
fly volumes list

# Monitor billing and usage
fly billing show
```

**Using Kamal (if configured):**

```bash
# View logs
kamal app logs -f

# Access Rails console
kamal app exec --interactive --reuse "bin/rails console"

# Restart app
kamal app restart

# Check app status
kamal app details
```

### **Backup Procedure (Weekly Recommended)**

```bash
# Option A: Using fly ssh to create and download backup
# 1. Create backup on VM
fly ssh console -C "tar -czf /tmp/chess-backup-$(date +%F).tar.gz /rails/db/*.sqlite3"

# 2. Download backup via SFTP
fly ssh sftp get /tmp/chess-backup-$(date +%F).tar.gz ./backups/

# 3. Verify backup integrity locally
tar -tzf ./backups/chess-backup-$(date +%F).tar.gz

# Option B: All in one command
fly ssh console -C "tar -czf - /rails/db/*.sqlite3" > backups/chess-backup-$(date +%F).tar.gz

# Store backups in secure location
# - Local encrypted drive
# - Cloud storage (Backblaze B2, AWS S3, etc.)
# - Git LFS (if small enough)
```

### **Restore Procedure** (Disaster Recovery)

```bash
# 1. Upload backup to VM
fly ssh sftp shell
put local-backup-2026-01-08.tar.gz /tmp/

# 2. SSH into VM and restore
fly ssh console
cd /rails/db
tar -xzf /tmp/local-backup-2026-01-08.tar.gz --strip-components=2
# Note: Adjust --strip-components based on tar structure

# 3. Restart app
exit
fly apps restart

# 4. Verify data restored
fly ssh console -C "bin/rails dbconsole"
# Run test queries to verify data
```

---

## 8. Cost Estimates

### **Fly.io Free Tier (Recommended Starting Point)**

| Item | Cost | Frequency | Notes |
|------|------|-----------|-------|
| **Fly.io VM (256MB)** | $0.00 | Monthly | Free tier: 3 shared-cpu-1x VMs up to 256MB RAM |
| **Persistent Volume (3GB)** | $0.00 | Monthly | Free tier includes 3GB persistent storage |
| **Outbound Transfer** | $0.00 | Monthly | Free tier includes 160GB/month (sufficient for low usage) |
| **SSL Certificate** | $0.00 | Free | Automatic Let's Encrypt via Fly.io edge |
| **Docker Registry (GHCR)** | $0.00 | Free | GitHub Container Registry (public images free) |
| **Domain Name** | ~$12/year | Yearly | Optional (Fly.io provides app-name.fly.dev subdomain free) |
| **Backup Storage** | ~$0-2/month | Monthly | Optional (local backups free, cloud storage minimal) |
| | | | |
| **Total (no domain)** | **$0.00/month** | | Free tier covers everything |
| **Total (with domain)** | **~$1/month** | | $12/year domain amortized |

---

### **Fly.io with 512MB RAM (Recommended if 256MB insufficient)**

| Item | Cost | Frequency | Notes |
|------|------|-----------|-------|
| **Fly.io VM (512MB)** | ~$2-3 | Monthly | Free tier + RAM upgrade (~$0.0000008/sec RAM) |
| **Persistent Volume (3GB)** | $0.00 | Monthly | Still within free tier |
| **Outbound Transfer** | $0.00 | Monthly | Still within free 160GB/month |
| **SSL Certificate** | $0.00 | Free | Automatic via Fly.io edge |
| **Docker Registry (GHCR)** | $0.00 | Free | GitHub Container Registry |
| **Domain Name** | ~$12/year | Yearly | Optional |
| | | | |
| **Total (no domain)** | **~$2-3/month** | | Most realistic for Rails app |
| **Total (with domain)** | **~$3-4/month** | | With domain amortized |

**Note:** 512MB RAM is likely necessary for Rails app with SQLite + Solid* stack. 256MB will probably OOM.

---

### **Cost Scaling Scenarios**

**If usage exceeds free tier:**

| Scenario | Expected Cost | When This Happens |
|----------|---------------|-------------------|
| **Stay on free tier** | $0/month | Usage stays extremely low: <10 concurrent users, <160GB transfer/month |
| **Upgrade to 512MB RAM** | $2-3/month | App experiences OOM errors (very likely) |
| **Add second VM (HA)** | ~$5-6/month | Need redundancy (volume still single-region) |
| **Exceed 160GB transfer** | $0.02/GB over | Unlikely unless traffic grows significantly |
| **Need more volume storage** | $0.15/GB/month | If databases exceed 3GB (also unlikely initially) |

**Cost Protection:**
- Set up billing alerts in Fly.io dashboard
- Monitor with `fly billing show`
- Free tier should cover extremely low usage scenario
- Worst case: ~$3-5/month if need 512MB RAM and some overage

---

### **Comparison with Alternatives**

| Provider | Plan | Monthly Cost | RAM | Storage | SSL | Notes |
|----------|------|--------------|-----|---------|-----|-------|
| **Fly.io** | Free + 512MB | **$2-3** | 512MB | 3GB volume | Free | Recommended |
| **Fly.io** | Free (256MB) | **$0** | 256MB | 3GB volume | Free | May OOM |
| Hetzner | CX22 | $4.75 | 4GB | 40GB SSD | Manual | More headroom |
| Oracle Cloud | ARM Free | $0 | 24GB | 200GB | Free | ARM complexity |
| DigitalOcean | Basic | $6 | 1GB | 25GB | Free | Too expensive for value |
| Render | Free | $0 | 512MB | - | Free | Spins down (unusable) |
| Railway | Hobby | $5+ usage | 512MB+ | 1GB | Free | Usage billing risk |

**Final Recommendation:** Fly.io with 512MB RAM (~$2-3/month) is best balance of cost, simplicity, and features for extremely low usage Rails app.

---

## 9. Recommendations for Next Steps

### **For the Implement Agent:**

1. **Gather Required Information from User**
   - Confirm Fly.io as hosting choice
   - Get Fly.io app name preference (will become app-name.fly.dev)
   - Determine preferred region (ord, iad, fra, etc.)
   - Collect GitHub username for GHCR (ghcr.io/username/chess)
   - Confirm memory allocation: Start with 256MB or go straight to 512MB?
   - Deployment tool preference: fly CLI, Kamal, or both?
   - Domain name (optional - can use Fly.io subdomain initially)
   - Backup strategy preference

2. **Break Down into Implementable Tasks**
   - Fly.io CLI installation steps (`brew install flyctl`)
   - Fly.io account creation and authentication
   - Step-by-step app creation and volume provisioning
   - Exact `fly.toml` configuration to create/update
   - Production.rb changes for Fly.io (hosts, SSL settings)
   - Registry authentication setup (GHCR personal access token)
   - Secrets management via `fly secrets set`
   - Health check endpoint configuration
   - First deployment commands (fly deploy vs kamal deploy)
   - Testing checklist for deployment verification (WebSockets, persistence, etc.)

3. **Create Implementation Checklist**
   - Pre-deployment checklist:
     - [ ] Fly.io CLI installed and authenticated
     - [ ] Fly.io app created
     - [ ] Persistent volume created (3GB)
     - [ ] GitHub PAT created with packages scope
     - [ ] Secrets configured (RAILS_MASTER_KEY)
     - [ ] fly.toml configuration finalized
     - [ ] Production.rb updated for Fly.io
   - Deployment day checklist:
     - [ ] Run tests (rspec, rubocop, brakeman)
     - [ ] Deploy via fly deploy or kamal deploy
     - [ ] Monitor logs during deployment
     - [ ] Verify health check passes
     - [ ] Test app in browser
     - [ ] Create test game and verify real-time moves
     - [ ] Verify database persistence (redeploy and check data)
     - [ ] Check memory usage, upgrade to 512MB if needed
   - Post-deployment verification:
     - [ ] SSL working (https://app-name.fly.dev)
     - [ ] WebSockets working (ActionCable for real-time moves)
     - [ ] Background jobs processing (Solid Queue)
     - [ ] Cache working (Solid Cache)
     - [ ] Database persistence across deployments
     - [ ] Health endpoint responding (/up)
   - Rollback procedures documented

4. **Prepare Troubleshooting Guide**
   - Common Fly.io deployment errors and solutions:
     - Health check failures
     - Volume mounting issues
     - OOM (Out of Memory) errors
     - SSL certificate problems (rare with Fly.io auto-SSL)
     - WebSocket connection issues
     - Database migration failures
     - Asset serving problems
   - Kamal-specific errors (if using Kamal):
     - SSH proxy connection issues with Fly.io
     - Docker build failures
     - Registry authentication problems
   - Memory optimization tips:
     - Reduce Puma workers
     - Tune Solid Queue polling
     - Monitor with `fly vm status`

5. **Document Fly.io-Specific Considerations**
   - Persistent volumes are regional (no auto-replication)
   - IPv6-first networking with IPv4 fallback
   - Health checks required for deployment success
   - Free tier limits and monitoring
   - Backup strategy for volumes
   - fly.toml vs deploy.yml configuration
   - When to use fly CLI vs Kamal commands

### **For the User:**

**Immediate Actions Needed:**

1. **Install Fly.io CLI:**
   ```bash
   brew install flyctl  # macOS
   # OR
   curl -L https://fly.io/install.sh | sh  # Linux/WSL
   ```

2. **Create Fly.io Account:**
   - Visit https://fly.io/app/sign-up
   - No credit card required for free tier experimentation
   - Authenticate CLI: `fly auth login`

3. **Provide Information:**
   - Desired Fly.io app name (will become app-name.fly.dev)
   - Preferred region (run `fly regions list` to see options)
   - GitHub username for GHCR (ghcr.io/YOUR_USERNAME/chess)
   - Memory preference: 256MB (free) or 512MB ($2-3/month)?
   - Custom domain (optional - can use Fly.io subdomain initially)

4. **Create GitHub Personal Access Token:**
   - Go to https://github.com/settings/tokens
   - Generate token with `write:packages` and `read:packages` scopes
   - Save token securely (needed for GHCR authentication)

5. **Review and Approve Plan:**
   - Comfortable with Fly.io as hosting provider?
   - Understand free tier limits and potential $2-3/month cost for 512MB RAM?
   - Backup strategy acceptable (manual weekly backups)?
   - Timeline expectations?

**Once Implementation Starts:**

1. Follow Implement agent's step-by-step instructions
2. Monitor first deployment closely
3. Test thoroughly: games, real-time moves, persistence
4. Set up billing alerts in Fly.io dashboard
5. Establish backup routine (weekly recommended)
6. Monitor memory usage and upgrade to 512MB if needed

---

**Decision Point:** Deployment Tool Strategy

Choose one of these approaches:

**Option A (Recommended for Simplicity):**
- Use `fly deploy` as primary deployment tool
- Use Kamal only if needed for specific operations
- Simpler, more integrated with Fly.io platform

**Option B (Kamal-First):**
- Use Kamal as primary deployment tool
- Configure Kamal to work with Fly.io's SSH proxy
- More consistent with Kamal workflow across providers
- More complex setup with Fly.io

**Option C (Hybrid):**
- Use both tools interchangeably
- Most flexible but requires understanding both
- fly.toml + deploy.yml configurations must stay in sync

---

## 10. Success Criteria

Deployment is considered successful when:

- [ ] Chess application accessible at production URL (https://app-name.fly.dev or custom domain)
- [ ] Automatic SSL/TLS working via Fly.io edge (valid certificate, no warnings)
- [ ] Users can create accounts, log in, and start games
- [ ] Real-time move updates work via ActionCable/Solid Cable over WebSockets
- [ ] SQLite databases persist across deployments (test with redeploy and verify data)
- [ ] Background jobs process successfully via Solid Queue
- [ ] Cache works via Solid Cache (verify faster subsequent page loads)
- [ ] Assets (CSS, JS, images) load correctly from CDN/edge
- [ ] `/up` health check returns 200 OK (test: `curl https://app-name.fly.dev/up`)
- [ ] Deployment time under 3-5 minutes for typical changes
- [ ] Rollback process works (test with `fly releases rollback`)
- [ ] Memory usage stable (no OOM errors; upgrade to 512MB if needed)
- [ ] Basic monitoring in place:
  - [ ] Health checks configured in fly.toml
  - [ ] Logs accessible via `fly logs`
  - [ ] Metrics visible in Fly.io dashboard
  - [ ] Billing alerts configured
- [ ] Backup process documented and tested:
  - [ ] Can create backup via `fly ssh console`
  - [ ] Can download backup locally
  - [ ] Backup integrity verified (tar can extract)
  - [ ] Restore procedure documented
- [ ] Total monthly cost within budget:
  - [ ] Staying on free tier ($0/month), OR
  - [ ] 512MB RAM upgrade only (~$2-3/month)
  - [ ] Transfer under 160GB/month (monitor with `fly billing show`)
- [ ] Operational documentation complete:
  - [ ] Deployment commands documented
  - [ ] Rollback procedure documented
  - [ ] Backup/restore procedure documented
  - [ ] Troubleshooting guide available
  - [ ] Secrets management process documented

**Additional Verification Tests:**

- [ ] Create game, make moves, verify both players see updates in real-time
- [ ] Deploy new version, verify existing game state preserved
- [ ] Simulate memory pressure, verify app remains stable (or upgrade to 512MB)
- [ ] Test WebSocket connection drop and reconnection (refresh page, verify game state)
- [ ] Verify volume mount: `fly ssh console` -> `ls /rails/db/` -> should see .sqlite3 files
- [ ] Test from different devices/networks to verify IPv6 and IPv4 connectivity
- [ ] Load test (optional): Verify app handles expected concurrent users without OOM

---

## Appendix A: Fly.io vs Traditional VPS Comparison

| Feature | Fly.io | Traditional VPS (Hetzner) |
|---------|--------|---------------------------|
| **Cost** | $0 (256MB) or $2-3 (512MB) | $5/month minimum |
| **Setup Complexity** | Simple (CLI-driven) | Moderate (manual provisioning) |
| **SSL/TLS** | Automatic, zero config | Manual (Let's Encrypt via Kamal) |
| **Health Checks** | Built-in, required | Manual configuration |
| **Networking** | IPv6-first, global edge | Traditional IPv4 |
| **Persistent Storage** | Volume (regional, 3GB free) | Disk storage (40GB+) |
| **RAM** | 256-512MB typical | 4GB+ typical |
| **Deployment Speed** | 2-3 minutes | 3-5 minutes |
| **Scaling** | Instant (fly scale) | Manual (resize VPS) |
| **Monitoring** | Built-in dashboard | Manual setup |
| **Backups** | Manual (fly ssh) | Manual (kamal exec or server cron) |
| **Best For** | Low-traffic apps, free tier | Higher traffic, predictable costs |

**Fly.io Advantages for This Project:**
- Free tier covers extremely low usage perfectly
- Automatic SSL means one less thing to configure
- Global edge network provides good performance worldwide
- Easy to scale if app gains traction
- Modern platform with excellent developer experience

**Traditional VPS Advantages:**
- More RAM headroom for growth
- Simpler volume persistence (just disk storage)
- No free tier limits to monitor
- Traditional SSH access (simpler for some ops)
- Predictable, fixed costs

---

## Appendix B: Fly.io-Specific Best Practices

### **Volume Management**
- **Volumes are regional:** Cannot be moved between regions without manual backup/restore
- **No automatic replication:** Implement regular backups (weekly recommended)
- **Size planning:** 3GB free tier sufficient for low usage; monitor with `fly volumes list`
- **Backup before scaling:** Always backup before attempting volume operations

### **Memory Optimization**
- **Start small, scale up:** Begin with 256MB, upgrade to 512MB if OOM errors occur
- **Monitor memory:** Use `fly vm status` and logs to track memory usage
- **Tune Puma workers:** Reduce workers if memory constrained (e.g., 2 workers instead of default)
- **Solid Queue tuning:** Adjust polling frequency if jobs causing memory pressure

### **Health Checks**
- **Required for deployments:** Fly.io won't route traffic until health check passes
- **Configure timeout:** Set reasonable timeout in fly.toml (e.g., 30 seconds for Rails boot)
- **Use Rails `/up` endpoint:** Built-in Rails 8.1 health check endpoint
- **Test locally:** Verify `/up` returns 200 OK before deploying

### **Networking**
- **IPv6-first:** Fly.io prioritizes IPv6; IPv4 available as fallback
- **WebSocket support:** Automatic HTTP upgrade support for ActionCable
- **Internal DNS:** Apps can communicate via `<app-name>.internal`
- **Edge network:** Global anycast routing for low latency worldwide

### **Deployment Strategy**
- **Blue-green by default:** Fly.io deploys new instances before stopping old ones
- **Health check gates:** New version must pass health checks before old version stops
- **Rollback ready:** Easy rollback via `fly releases rollback`
- **Monitor during deploy:** Use `fly logs -f` to watch deployment progress

### **Cost Management**
- **Set billing alerts:** Configure in Fly.io dashboard to notify before exceeding budget
- **Monitor usage:** Regular `fly billing show` checks
- **Understand pricing:** RAM and transfer are primary cost drivers
- **Free tier limits:** 3 VMs (256MB each), 3GB storage, 160GB transfer
- **Scaling costs:** Each additional GB RAM ~$2-3/month, additional storage $0.15/GB/month

### **Security**
- **Secrets via CLI:** Always use `fly secrets set`, never commit secrets
- **Private volumes:** Volumes not accessible from outside app
- **Automatic SSL:** Fly.io handles certificate issuance and renewal
- **Regular updates:** Keep Ruby, Rails, gems updated for security patches

---

## Appendix C: Alternative Hosting Detailed Comparison

| Provider | Plan | Cost | CPU | RAM | Storage | Pros | Cons |
|----------|------|------|-----|-----|---------|------|------|
| **Fly.io** | Free + 512MB | **$2-3/mo** | Shared x86 | 512MB | 3GB volume | Best for low traffic, auto SSL, modern platform | May need RAM upgrade, volume regional |
| **Fly.io** | Free (256MB) | **$0** | Shared x86 | 256MB | 3GB volume | Truly free | Likely too small for Rails |
| **Hetzner** | CX22 | $4.75/mo | 2 vCPU x86 | 4GB | 40GB SSD | More RAM, predictable cost, simple persistence | Not free, manual SSL setup |
| **Oracle** | ARM Free | $0 | 4 ARM cores | 24GB | 200GB | FREE! Huge specs | ARM complexity, approval process |
| **DigitalOcean** | Basic | $6/mo | 1 vCPU x86 | 1GB | 25GB SSD | Dev-friendly | 1GB RAM too small, more expensive |
| **Fly.io** | Multiple VMs | $5-10/mo | Shared x86 | 512MB+ | 3GB+ | High availability | Overkill for extremely low usage |
| **Render** | Free | $0 | Shared | 512MB | - | Easy setup | Spins down (15min idle) - unusable for real-time |
| **Railway** | Hobby | $5+usage | Shared | 512MB+ | 1GB | Modern platform | Usage billing risk, more expensive |

**Final Recommendation Rationale:**

**Choose Fly.io ($2-3/month with 512MB) if:**
- ✅ Usage is extremely low (free tier covers transfer)
- ✅ Want automatic SSL with zero configuration
- ✅ Prefer modern, CLI-driven workflow
- ✅ Budget can handle $2-3/month (nearly free)
- ✅ Comfortable with Fly.io-specific volume management

**Choose Hetzner Cloud CX22 ($5/month) if:**
- ✅ Want more RAM headroom (4GB vs 512MB)
- ✅ Prefer predictable, fixed costs
- ✅ Want simpler disk persistence (no volume concepts)
- ✅ Prefer traditional VPS experience
- ✅ Expect traffic to grow beyond free tier limits

**Choose Oracle Cloud ARM (Free) if:**
- ✅ Budget absolutely must be $0 forever
- ✅ Willing to handle ARM cross-compilation complexity
- ✅ Don't mind Oracle's interface and approval process
- ✅ Have time for more complex setup

For this project's "extremely low usage" requirement, **Fly.io with 512MB RAM upgrade is optimal**: nearly free (~$2-3/month), modern platform, auto SSL, perfect for low-traffic Rails apps.
