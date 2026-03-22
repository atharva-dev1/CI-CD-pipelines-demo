# CI/CD Pipeline Demo — Atharva Sharma

A production-grade CI/CD pipeline demo featuring automated testing, Docker containerization, and zero-downtime deployment to AWS EC2 via GitHub Actions.

---

## Architecture

```
Developer pushes to main
         │
         ▼
┌─────────────────────┐
│   GitHub Actions    │
│                     │
│  Job 1: Test        │  ← npm test + coverage
│  Job 2: Build+Push  │  ← Docker build → DockerHub
│  Job 3: Deploy      │  ← SSH into EC2 → pull → restart
│  Job 4: Notify      │  ← Alert on failure
└─────────────────────┘
         │
         ▼
┌─────────────────────┐
│     AWS EC2         │
│                     │
│  Nginx :80          │  ← Reverse proxy
│    └─▶ App :3000    │  ← Node.js in Docker
└─────────────────────┘
```

---

## Tech Stack

| Layer | Tool |
|---|---|
| App | Node.js + Express |
| Containerization | Docker (multi-stage build) |
| CI/CD | GitHub Actions |
| Registry | DockerHub |
| Server | AWS EC2 (Ubuntu) |
| Reverse Proxy | Nginx |
| IAM | AWS IAM (least-privilege) |

---

## Local Setup

```bash
# Clone the repo
git clone https://github.com/atharva-dev1/cicd-pipeline-demo
cd cicd-pipeline-demo

# Run with Docker Compose (app + nginx)
docker compose up --build

# App:   http://localhost:3000
# Nginx: http://localhost:80
```

### Run tests locally
```bash
npm install
npm test
```

### Build Docker image manually
```bash
docker build -t cicd-demo:local .
docker run -p 3000:3000 cicd-demo:local
curl http://localhost:3000/health
```

---

## GitHub Secrets Required

Go to: **GitHub Repo → Settings → Secrets → Actions → New repository secret**

| Secret | Value |
|---|---|
| `DOCKERHUB_USERNAME` | Your DockerHub username |
| `DOCKERHUB_TOKEN` | DockerHub access token (not password) |
| `EC2_HOST` | Your EC2 public IP address |
| `EC2_SSH_KEY` | Contents of your EC2 `.pem` private key file |

---

## EC2 Setup (one-time)

```bash
# 1. Launch EC2: Ubuntu 22.04, t2.micro, Security Group: allow 22, 80, 443

# 2. Bootstrap the instance
ssh ubuntu@<EC2-IP> 'bash -s' < ec2-setup.sh

# 3. Done — now push to main and watch the pipeline deploy!
```

---

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Welcome message |
| GET | `/health` | Health check (used by Docker + load balancers) |
| GET | `/api/info` | App info |

---

## Pipeline Stages

### 1. Test
- Installs dependencies with `npm ci` (reproducible installs)
- Runs Jest tests with coverage report
- Uploads coverage artifact

### 2. Build & Push
- Builds multi-stage Docker image (production stage only ~120MB)
- Tags image with Git SHA + `latest`
- Pushes to DockerHub with layer caching (60% faster rebuilds)

### 3. Deploy
- SSH into EC2 using private key
- Pulls latest image from DockerHub
- Zero-downtime swap: stops old container, starts new one
- Validates health check before finishing
- Reloads Nginx config
- Prunes old images to save disk space

---

## IAM Security

The EC2 instance runs with a least-privilege IAM role (`iam-policy.json`):
- Can pull from ECR
- Can read/write to a specific S3 bucket
- Can read SSM parameters
- Cannot do anything else

---

## Interview Talking Points

1. **Why multi-stage Docker build?** — Separates build-time deps from runtime deps. Image goes from ~900MB to ~120MB. Attack surface reduced.

2. **Why `npm ci` instead of `npm install`?** — Reproducible installs. Fails if `package-lock.json` is out of sync. Faster in CI.

3. **Why non-root user in Docker?** — If the container is compromised, attacker gets limited OS permissions.

4. **Why layer caching (`cache-from: type=gha`)?** — GitHub Actions caches Docker layers between runs. Cuts build time from 3min to 45sec.

5. **Why IAM least-privilege?** — Even if credentials leak, the blast radius is limited. EC2 can only pull images and read specific S3 paths.
