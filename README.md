# Highly Available Web Tier on AWS

A highly available web application deployed on AWS in **Asia Pacific (Tokyo) `ap-northeast-1`**. It uses a custom VPC with public and private subnets across two Availability Zones, an internet-facing Application Load Balancer, and an Auto Scaling group of nginx servers that live in private subnets.

## Live Output

Browsing to the load balancer DNS name returns the page served by the web tier:

```
http://alb-2087888852.ap-northeast-1.elb.amazonaws.com/
```

<img width="437" height="167" alt="free3" src="https://github.com/user-attachments/assets/5e2614c7-bafd-4fc7-9b79-747a9d38964d" />


---

## Architecture

<img width="1306" height="1351" alt="image" src="https://github.com/user-attachments/assets/9e2488b5-89cf-4afa-a49b-94ac57a3b68c" />

| Component | Value |
|---|---|
| Region | ap-northeast-1 (Tokyo) |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | ap-northeast-1a, ap-northeast-1c |
| Public subnets | public-1, public-2 (ALB, NAT gateways) |
| Private app subnets | app-1 (10.0.10.0/24), app-2 (10.0.11.0/24) |
| Private DB subnets | db-1, db-2 (reserved for the database tier) |
| Internet access | 1 Internet Gateway, 2 NAT Gateways (one per AZ) |
| Load balancer | Application Load Balancer `ALB`, internet-facing |
| Compute | Auto Scaling group `autoscaling`, c7i-flex.large |
| Capacity | Desired 2, Min 2, Max 3 |
| Web server | nginx (installed through launch template user data) |

---

## AWS Services Used

VPC, Subnets, Route Tables, Internet Gateway, NAT Gateway, Elastic IP, Security Groups, EC2, Launch Templates, EC2 Auto Scaling, Application Load Balancer, Target Groups, IAM, Systems Manager (Session Manager).

---

## Implementation Steps

### 1. Network (VPC)
- Created VPC `10.0.0.0/16`.
- Created 6 subnets across 2 AZs: `public-1/2`, `app-1/2`, `db-1/2`, each a `/24`.
- Created an Internet Gateway and attached it to the VPC.
- `Public-RT` routes `0.0.0.0/0` to the Internet Gateway (associated with the public subnets).
- Created two NAT gateways (`nat-1`, `nat-2`).
- `Private-App-RT-1` and `Private-App-RT-2` route `0.0.0.0/0` to the NAT gateways (associated with `app-1` and `app-2`).

<img width="849" height="339" alt="free2" src="https://github.com/user-attachments/assets/aaf390c2-d597-4de6-ada4-b125fae5d679" />


### 2. Security Groups
- `APP-SG` is attached to the web instances. It allows HTTP (80) from the load balancer's security group.
- The load balancer's security group allows HTTP (80) from the internet.

<img width="839" height="203" alt="free8" src="https://github.com/user-attachments/assets/54b6de6e-fa48-4d91-83b4-daa8a8fc484e" />


### 3. Launch Template
- Template `Launch-Template` uses an Ubuntu AMI, instance type `c7i-flex.large`, and security group `APP-SG`.
- An IAM instance profile (`three-tier-ec2-role`, with `AmazonSSMManagedInstanceCore`) allows Session Manager access.
- User data installs and configures nginx (see below).
- The Auto Scaling group always uses the **Latest** template version.

<img width="810" height="375" alt="free9" src="https://github.com/user-attachments/assets/fdd3a5b5-cc40-4792-936c-6da1b6a4d3fd" />


**User data script** (`user-data/web-nginx.sh`):

```bash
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
```

### 4. Target Group and Load Balancer
- Target group `target` (HTTP :80) with health check path `/health` and success code `200`.
- Internet-facing Application Load Balancer `ALB` across both public subnets, with an HTTP :80 listener forwarding to `target`.

<img width="826" height="361" alt="free4" src="https://github.com/user-attachments/assets/1cb1eda6-d4d1-431a-aa46-f427b732980d" />
<img width="817" height="412" alt="free7" src="https://github.com/user-attachments/assets/19a64204-425a-44ea-8fe2-e95abf09dd46" />


### 5. Auto Scaling Group
- Auto Scaling group `autoscaling` spans the private subnets `app-1` and `app-2`.
- Attached to target group `target`.
- Health checks: EC2 and Elastic Load Balancing, with a 300 second grace period.
- Desired 2, Min 2, Max 3.

<img width="821" height="370" alt="free5" src="https://github.com/user-attachments/assets/c219df8c-3b53-4052-97fa-bf8606d55963" />


---

## Verification

### Targets are healthy in both Availability Zones
Both registered targets pass the load balancer health check, one in `ap-northeast-1a` and one in `ap-northeast-1c`.


### Instances run in private subnets across two AZs
The instances have no public IP address and run in different Availability Zones. The terminated entries are earlier instances that the Auto Scaling group replaced.



---

## High Availability Test

1. Keep the website open and refresh it continuously.
2. Terminate one of the two running instances in the EC2 console.
3. The website continues to respond because the other instance in the other AZ serves the traffic.
4. The load balancer marks the terminated instance unhealthy and stops sending traffic to it.
5. The Auto Scaling group launches a replacement instance automatically, and the target group returns to 2 healthy targets.

Optional live check from a terminal:

```bash
while true; do curl -s -o /dev/null -w "%{http_code}\n" http://alb-2087888852.ap-northeast-1.elb.amazonaws.com/; sleep 2; done
```

---

## Troubleshooting Notes (Lessons Learned)

| Symptom | Cause | Fix |
|---|---|---|
| Targets unhealthy, "Request timed out" | Instances were launched in the wrong VPC or with the wrong security group | Created instances through the Auto Scaling group in the `app-1` / `app-2` subnets with `APP-SG` |
| `504 Gateway Time-out` | Load balancer could not reach port 80 on the instances | Allowed HTTP 80 from the load balancer's security group |
| `/health` returned 404 | nginx used its default site configuration | Replaced the config with `conf.d/app.conf` and removed `sites-enabled/default` |
| Session Manager "not connected" | No IAM instance profile on the instances | Attached the SSM role through the launch template |
| Fixes disappeared when instances were replaced | Manual changes were made on individual servers | Moved the configuration into the launch template user data |

---

## Security Practices

- Web instances sit in private subnets with no public IP addresses.
- Only the load balancer is exposed to the internet.
- Instance access uses Session Manager (IAM) instead of SSH keys.
- No access keys or key pair files are stored in this repository.

---

## Future Improvements

- Add an application tier (Flask API) behind an internal load balancer.
- Add a database tier with Amazon RDS Multi-AZ in the `db-1` and `db-2` subnets.
- Add HTTPS with AWS Certificate Manager and a Route 53 domain.
- Add CloudWatch alarms and AWS WAF.
- Rebuild the project with Terraform or CloudFormation.

---

## Cleanup

To avoid charges, delete resources in this order: Auto Scaling group, load balancer, target group, NAT gateways, Elastic IPs, VPC, launch template, IAM role.

---

## Repository Structure

```
.
├── README.md
├── user-data/
│   └── web-nginx.sh
└── screenshots/
    ├── 01-website-output.png
    ├── 02-vpc-resource-map.png
    ├── 03-target-group-healthy.png
    ├── 04-auto-scaling-group.png
    ├── 05-ec2-instances.png
    ├── 06-load-balancer.png
    ├── 07-security-groups.png
    └── 08-launch-template.png
```

## Author

Ashwini
