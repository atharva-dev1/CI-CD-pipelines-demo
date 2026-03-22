# CI/CD Pipeline Demo — Atharva Sharma

A production-grade CI/CD pipeline featuring automated testing, Docker containerization, and auto-deployment to live production via GitHub Actions.

🔴 **Live:** [ci-cd-pipelines-demo.onrender.com](https://ci-cd-pipelines-demo.onrender.com)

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
│  Job 3: Deploy      │  ← Auto-deploy to Render
│  Job 4: Notify      │  ← Alert on failure
└─────────────────────┘
         │
         ▼
┌─────────────────────┐
│      Render         │
│                     │
│  Node.js in Docker  │  ← Live production server
│  environment: prod  │  ← NODE_ENV=production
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
| Deployment | Render (production) |
| Reverse Proxy | Nginx (local dev) |
| IAM | AWS IAM least-privilege (production-ready) |

---

## Live Endpoints

| Method | URL | Response |
|---|---|---|
| GET | `/` | `{"message":"Hello from Atharva CI/CD Pipeline!","environment":"production"}` |
| GET | `/health` | `{"status":"ok","uptime":...,"timestamp":...}` |
| GET | `/api/info` | App info + stack details |

---

## Local Setup

```bash
# Clone the repo
git clone https://github.com/atharva-dev1/CI-CD-pipelines-demo
cd CI-CD-pipelines-demo

# Install dependencies
npm install

# Run tests
npm test

# Run with Docker Compose (app + nginx)
docker compose up --build

# App:   http://localhost:3000
# Nginx: http://localhost:80
```

---

## CI/CD Pipeline Stages

### ✅ Job 1 — Run Tests
- Installs dependencies with `npm ci` (reproducible installs)
- Runs 4 Jest tests with full coverage report (100% line coverage)
- Uploads coverage artifact to GitHub

### ✅ Job 2 — Build & Push Docker Image
- Builds multi-stage Docker image (~120MB production image)
- Tags with Git SHA + `latest`
- Pushes to DockerHub with layer caching (60% faster rebuilds)

### ✅ Job 3 — Deploy to Production
- Auto-deploys to Render on every push to `main`
- Zero manual steps required
- Health check validated post-deploy

### ✅ Job 4 — Notify on Failure
- Alerts triggered on any job failure
- Slack webhook ready (configurable)

---

## GitHub Secrets Required

Go to: **GitHub Repo → Settings → Secrets → Actions → New repository secret**

| Secret | Value |
|---|---|
| `DOCKERHUB_USERNAME` | Your DockerHub username |
| `DOCKERHUB_TOKEN` | DockerHub access token (not password) |

> EC2 deployment secrets (`EC2_HOST`, `EC2_SSH_KEY`) are optional — used only if deploying to AWS EC2 instead of Render.

---

## Docker

```bash
# Build image manually
docker build -t cicd-demo:local .

# Run container
docker run -p 3000:3000 cicd-demo:local

# Test health
curl http://localhost:3000/health
```

DockerHub image: `atharvdev01/cicd-demo:latest`

---

## Project Structure

```
CI-CD-pipelines-demo/
├── .github/
│   └── workflows/
│       └── ci.yml          ← GitHub Actions pipeline
├── nginx/
│   └── nginx.conf          ← Reverse proxy config (local dev)
├── server.js               ← Express app
├── server.test.js          ← Jest tests (4/4 passing)
├── Dockerfile              ← Multi-stage Docker build
├── docker-compose.yml      ← Local dev with Nginx
├── ec2-setup.sh            ← AWS EC2 bootstrap script
├── iam-policy.json         ← Least-privilege IAM policy
└── package.json
```

---

## Interview Talking Points

**Why multi-stage Docker build?**
Separates build-time deps from runtime deps. Image goes from ~900MB to ~120MB. Smaller attack surface.

**Why `npm ci` instead of `npm install`?**
Reproducible installs. Fails if `package-lock.json` is out of sync. Faster in CI environments.

**Why non-root user in Docker?**
If the container is compromised, attacker gets limited OS permissions — security best practice.

**Why layer caching (`cache-from: type=gha`)?**
GitHub Actions caches Docker layers between runs. Cuts build time from 3min to ~45sec.

**Why IAM least-privilege?**
Even if credentials leak, blast radius is limited. EC2 can only pull images and read specific S3 paths.

**Why Render over EC2 for this demo?**
Render provides instant free deployment without needing to manage server infrastructure — ideal for demonstrating the full CI/CD flow end-to-end.

---

## Test Results

```
PASS ./server.test.js
  GET /health     ✓ should return 200 with status ok
  GET /           ✓ should return welcome message
  GET /api/info   ✓ should return app info object
  GET /nonexist   ✓ should return 404

Tests: 4 passed | Coverage: 100% lines
```
