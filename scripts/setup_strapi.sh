#!/bin/bash
set -e
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting User Data Script..."

# 1. Update Packages
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y

# 2. Install Git and Build Essentials
apt-get install -y git build-essential

# 3. Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs

# Check versions
node -v
npm -v
git --version

# Install Yarn
npm install -g yarn

# 4. Setup Swap (2GB) - Crucial for t3.micro
if [ ! -f /swapfile ]; then
    dd if=/dev/zero of=/swapfile bs=128M count=16
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile
    echo "/swapfile swap swap defaults 0 0" >> /etc/fstab
fi

# 5. Clone Strapi Repository
cd /home/ubuntu
git clone https://github.com/1YUVARAJ1/strapi.git
cd strapi

# Change ownership to ubuntu user
chown -R ubuntu:ubuntu /home/ubuntu/strapi

# 6. Install Dependencies
# Run as ubuntu user
sudo -u ubuntu yarn install

# 7. Build Strapi
sudo -u ubuntu yarn build

# 8. Start Strapi with PM2
npm install -g pm2
# Start as ubuntu user using yarn start
sudo -u ubuntu pm2 start yarn --name "strapi" -- start
sudo -u ubuntu pm2 save
# Enable PM2 startup
env PATH=$PATH:/usr/bin /usr/lib/node_modules/pm2/bin/pm2 startup systemd -u ubuntu --hp /home/ubuntu
systemctl start pm2-ubuntu

echo "Strapi setup complete!"
