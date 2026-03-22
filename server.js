const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());

// Health check endpoint — required for CI/CD health probes
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || 'local'
  });
});

// Home route
app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Atharva CI/CD Pipeline!',
    environment: process.env.NODE_ENV || 'development'
  });
});

// Sample API route
app.get('/api/info', (req, res) => {
  res.json({
    app: 'cicd-demo',
    author: 'Atharva Sharma',
    stack: ['Node.js', 'Docker', 'GitHub Actions', 'AWS EC2']
  });
});

const server = app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = { app, server };
