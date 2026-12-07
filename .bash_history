apt install
git install
git --version
git config --global user.name "Ashwini2424"
user-data/web-nginx.sh
#!/bin/bash
if command -v apt-get >/dev/null 2>&1; then   apt-get update -y;   apt-get install -y nginx;   rm -f /etc/nginx/sites-enabled/default; else   dnf install -y nginx; fi
cat > /etc/nginx/conf.d/app.conf <<'N'
server {
  listen 80 default_server;
  location /health { default_type text/plain; return 200 'ok'; }
  location / { default_type text/plain; return 200 'Web tier is up\n'; }
}
N

systemctl enable nginx
systemctl restart nginx
# Highly Available Web Tier on AWS
## Overview
A highly available web application on AWS (Tokyo, ap-northeast-1) using a
custom VPC, public and private subnets across 2 Availability Zones, an
Application Load Balancer and an Auto Scaling group running nginx.
## Architecture
Internet -> ALB (public subnets, 2 AZs) -> Auto Scaling group
(private subnets app-1 / app-2) -> nginx on EC2
Outbound internet through 2 NAT gateways (one per AZ).
## AWS services used
VPC, subnets, route tables, Internet Gateway, NAT Gateway, Security Groups,
EC2, Launch Template, Auto Scaling, Application Load Balancer, Target Group,
IAM, Systems Manager.
## Steps
1. Created VPC 10.0.0.0/16 with 6 subnets across 2 AZs
2. Created Internet Gateway, 2 NAT gateways and route tables
3. Created security groups (ALB -> instances on port 80)
4. Created a launch template with nginx user data
5. Created a target group (health check /health) and an ALB
6. Created an Auto Scaling group (min 2, max 3) across app-1 and app-2
## High availability test
Terminated one instance; the site kept responding and the Auto Scaling
group launched a replacement automatically.
## Screenshots
## Cleanup
Deleted ASG, ALB, target group, NAT gateways, Elastic IPs and the VPC.
git pull origin main --allow-unrelated-histories
https://github.com/Ashwini2424/aws-highly-available-three-tier.git
sudo apt-get install -y git 2>/dev/null || sudo dnf install -y git
set +H
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir -p ~/aws-ha-project/user-data ~/aws-ha-project/screenshots
cd ~/aws-ha-project
cat > user-data/web-nginx.sh <<'EOF'
#!/bin/bash
if command -v apt-get >/dev/null 2>&1; then
  apt-get update -y
  apt-get install -y nginx
  rm -f /etc/nginx/sites-enabled/default
else
  dnf install -y nginx
fi
cat > /etc/nginx/conf.d/app.conf <<'N'
server {
  listen 80 default_server;
  location /health { default_type text/plain; return 200 'ok'; }
  location / { default_type text/plain; return 200 'Web tier is up\n'; }
}
N
systemctl enable nginx
systemctl restart nginx
EOF

cat > README.md <<'EOF'
# Highly Available Web Tier on AWS

## Overview
A highly available web application on AWS (Tokyo, ap-northeast-1) using a custom VPC,
public and private subnets across 2 Availability Zones, an Application Load Balancer
and an Auto Scaling group running nginx.

## Architecture
Internet -> ALB (public subnets, 2 AZs) -> Auto Scaling group (private subnets app-1 / app-2) -> nginx on EC2.
Outbound internet goes through 2 NAT gateways (one per AZ).

## AWS services used
VPC, Subnets, Route Tables, Internet Gateway, NAT Gateway, Security Groups, EC2,
Launch Template, Auto Scaling, Application Load Balancer, Target Group, IAM, Systems Manager.

## Steps
1. Created VPC 10.0.0.0/16 with 6 subnets across 2 AZs
2. Created Internet Gateway, 2 NAT gateways and route tables
3. Created security groups (ALB to instances on port 80)
4. Created a launch template with nginx user data
5. Created a target group (health check /health) and an ALB
6. Created an Auto Scaling group (min 2, max 3) across app-1 and app-2

## High availability test
Terminated one instance. The site kept responding and the Auto Scaling group launched a replacement.

## Screenshots
See the screenshots folder.
EOF

sudo apt-get install -y git 2>/dev/null || sudo dnf install -y git
set +H
git config --global user.name "Ashwini2424"
mkdir -p ~/aws-ha-project/user-data ~/aws-ha-project/screenshots
cd ~/aws-ha-project
touch nginx.txt
cat nginx.txt
vim nginx.txt
touch nginx.txt
vim nginx.txt
cat > user-data/web-nginx.sh <<'EOF'
#!/bin/bash
if command -v apt-get >/dev/null 2>&1; then
  apt-get update -y
  apt-get install -y nginx
  rm -f /etc/nginx/sites-enabled/default
else
  dnf install -y nginx
fi
cat > /etc/nginx/conf.d/app.conf <<'N'
server {
  listen 80 default_server;
  location /health { default_type text/plain; return 200 'ok'; }
  location / { default_type text/plain; return 200 'Web tier is up\n'; }
}
N
systemctl enable nginx
systemctl restart nginx
EOF

cat > README.md <<'EOF'
# Highly Available Web Tier on AWS

## Overview
A highly available web application on AWS (Tokyo, ap-northeast-1) using a custom VPC,
public and private subnets across 2 Availability Zones, an Application Load Balancer
and an Auto Scaling group running nginx.

## Architecture
Internet -> ALB (public subnets, 2 AZs) -> Auto Scaling group (private subnets app-1 / app-2) -> nginx on EC2.
Outbound internet goes through 2 NAT gateways (one per AZ).

## AWS services used
VPC, Subnets, Route Tables, Internet Gateway, NAT Gateway, Security Groups, EC2,
Launch Template, Auto Scaling, Application Load Balancer, Target Group, IAM, Systems Manager.

## Steps
1. Created VPC 10.0.0.0/16 with 6 subnets across 2 AZs
2. Created Internet Gateway, 2 NAT gateways and route tables
3. Created security groups (ALB to instances on port 80)
4. Created a launch template with nginx user data
5. Created a target group (health check /health) and an ALB
6. Created an Auto Scaling group (min 2, max 3) across app-1 and app-2

## High availability test
Terminated one instance. The site kept responding and the Auto Scaling group launched a replacement.

## Screenshots
See the screenshots folder.
EOF

kill %1 2>/dev/null
rm -f ~/nginx.txt
set +H
mkdir -p ~/aws-ha-project/user-data ~/aws-ha-project/screenshots
mv ~/README.md ~/aws-ha-project/
cd ~/aws-ha-project
cat > user-data/web-nginx.sh <<'EOF'
#!/bin/bash
if command -v apt-get >/dev/null 2>&1; then
  apt-get update -y
  apt-get install -y nginx
  rm -f /etc/nginx/sites-enabled/default
else
  dnf install -y nginx
fi
cat > /etc/nginx/conf.d/app.conf <<'N'
server {
  listen 80 default_server;
  location /health { default_type text/plain; return 200 'ok'; }
  location / { default_type text/plain; return 200 'Web tier is up\n'; }
}
N
systemctl enable nginx
systemctl restart nginx
EOF

ls -R ~/aws-ha-project
apt-get install -y git
git config --global user.name "Ashwini2424"
git init
git add .
git commit -m "Add AWS highly available web tier project"
git branch -M main
git remote add origin https://github.com/Ashwini2424/aws-highly-available-three-tier.git
git push -u origin main
