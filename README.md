# Project Blueprint

The network from my AWS Citadel project, rebuilt as Terraform code and scanned with Checkov before anything is created. It needs no AWS account: by default Terraform only previews with fake credentials.

## What it builds

```
Internet
   |
Application Load Balancer (public subnets a, b)
   |
Two web servers (private subnets a, b)  <-- NAT gateway for outbound HTTPS
   |
VPC Flow Logs -> CloudWatch
```

- A VPC with two public and two private subnets
- Internet gateway, route tables and a NAT gateway
- Security groups (the web servers accept port 80 only from the load balancer) and a network ACL for the private subnets
- Two web servers with no public address, IMDSv2 only, encrypted disks, and an IAM role for Systems Manager (no SSH, no port 22)
- An Application Load Balancer, and VPC Flow Logs kept for 365 days

Plan result: about 43 resources to add.

## Security scan (Checkov)

| | Passed | Failed | Skipped |
|---|---|---|---|
| Before fixes | 103 | 13 | 0 |
| After fixes | 106 | 0 | 10 |

**Fixed:** locked down the default security group, raised log retention to 365 days, enabled detailed monitoring.

*Accepted, with the reason written next to each one in the code (`#checkov:skip`):*

| Finding | Reason |
|---|---|
| Public HTTP on the load balancer (CKV_AWS_260) | A public website needs it until HTTPS is added |
| Web server rule flagged for port 80 (CKV_AWS_260) | Source is the load balancer security group, not the internet; likely a false positive |
| Deletion protection off (CKV_AWS_150) | The lab must be destroyable |
| HTTP listener, TLS version, no redirect, HTTP to targets (CKV_AWS_2, CKV_AWS_103, CKV2_AWS_20, CKV_AWS_378) | No domain or certificate yet; HTTPS is a stretch goal |
| ALB access logs, WAF (CKV_AWS_91, CKV2_AWS_28) | Stretch goals |
| KMS key on the log group (CKV_AWS_158) | Default encryption is enough for the lab |

## How to run it

```bash
terraform init
terraform validate
terraform plan
checkov -d . --framework terraform
```

Switches: `-var enable_nat=false` and `-var enable_alb=false` remove the two parts that bill by the hour. To use real AWS, set `-var offline=false` and give a real `ami_id`.

## Limits

- Offline planning only previews; nothing here has been applied to a real account.
- The load balancer uses HTTP only. Production would need HTTPS.
- State files, variable files and keys are never committed (see `.gitignore`).

## License

MIT
