#!/bin/bash
# ─────────────────────────────────────────────────────────
# EC2 Bootstrap Script
# Run this ONCE after launching your EC2 Ubuntu instance:
#   ssh ubuntu@<EC2-IP> 'bash -s' < ec2-setup.sh
# ─────────────────────────────────────────────────────────

set -e

echo ">>> Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

# ── Install Docker ────────────────────────────────────────
echo ">>> Installing Docker..."
sudo apt-get install -y ca-certificates curl gnupg lsb-release

sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io

# Add ubuntu user to docker group (no sudo needed for docker commands)
sudo usermod -aG docker ubuntu
sudo systemctl enable docker
sudo systemctl start docker

# ── Install Nginx ─────────────────────────────────────────
echo ">>> Installing Nginx..."
sudo apt-get install -y nginx

# ── Configure Nginx as reverse proxy ─────────────────────
echo ">>> Configuring Nginx..."
sudo tee /etc/nginx/sites-available/cicd-app > /dev/null <<'EOF'
server {
    listen 80;
    server_name _;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;

    location /health {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        access_log off;
    }

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF

# Enable the site
sudo ln -sf /etc/nginx/sites-available/cicd-app /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

# ── Create app directory ──────────────────────────────────
mkdir -p /home/ubuntu/app

echo ""
echo "✅ EC2 setup complete!"
echo "   Docker version: $(docker --version)"
echo "   Nginx version:  $(nginx -v 2>&1)"
echo ""
echo "Next steps:"
echo "  1. Add EC2_HOST, EC2_SSH_KEY, DOCKERHUB_USERNAME, DOCKERHUB_TOKEN"
echo "     as secrets in your GitHub repository settings."
echo "  2. Push to main branch — the pipeline will auto-deploy!"
