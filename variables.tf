variable "region" {
  description = "AWS region. Availability zones are built from it (region + a, region + b)."
  type        = string
  default     = "us-east-1"
}

variable "offline" {
  description = "true = plan with fake credentials, no AWS account needed. false = talk to real AWS."
  type        = bool
  default     = true
}

variable "vpc_cidr" {
  description = "Address range of the whole network."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Public subnets, keyed by availability zone letter."
  type        = map(string)
  default = {
    a = "10.0.1.0/24"
    b = "10.0.2.0/24"
  }
}

variable "private_subnets" {
  description = "Private subnets, keyed by availability zone letter."
  type        = map(string)
  default = {
    a = "10.0.11.0/24"
    b = "10.0.12.0/24"
  }
}

variable "instance_type" {
  description = "Size of the web servers."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI for the web servers (Amazon Linux 2023 in your region). The default is a placeholder that is fine for offline planning."
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "enable_nat" {
  description = "Create the NAT gateway. It bills by the hour while it exists."
  type        = bool
  default     = true
}

variable "enable_alb" {
  description = "Create the load balancer. It bills by the hour while it exists."
  type        = bool
  default     = true
}
