#!/bin/bash

# Update installed packages
dnf update -y

# Install Nginx
dnf install -y nginx

# Create custom website
cat > /usr/share/nginx/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AWS DevOps Automation</title>
</head>
<body>
    <h1>AWS DevOps Project</h1>
    <h2>Terraform User Data Automation</h2>
    <p>Nginx installed automatically!</p>
    <p>Website deployed during EC2 launch.</p>
    <p>Status: Successfully Automated</p>
</body>
</html>
EOF

# Enable and start Nginx
systemctl enable nginx
systemctl start nginx
