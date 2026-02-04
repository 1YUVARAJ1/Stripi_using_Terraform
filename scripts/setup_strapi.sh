#!/bin/bash
set -e
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting User Data Script..."

# 1. Update Packages
yum update -y

# 2. Install Git
yum install -y git

# 3. Install Node.js 18
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
yum install -y nodejs

# Check versions
node -v
npm -v
git --version

# 4. Setup Swap (2GB) - Crucial for t3.micro
dd if=/dev/zero of=/swapfile bs=128M count=16
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo "/swapfile swap swap defaults 0 0" >> /etc/fstab

# 5. Clone Strapi Repository
cd /home/ec2-user
git clone https://github.com/1YUVARAJ1/strapi.git
cd strapi

# 6. Install Dependencies
# Setting unsafe-perm to true to avoid permission issues if run as root
npm config set unsafe-perm true
npm install

# 7. Build Strapi
npm run build

# 8. Start Strapi with PM2 for persistence
npm install -g pm2
pm2 start npm --name "strapi" -- run start
pm2 save
pm2 startup systemd -u ec2-user --hp /home/ec2-user

echo "Strapi setup complete!"
