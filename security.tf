# ---------- Security groups (stateful, allow rules only) ----------

resource "aws_security_group" "alb" {
  name        = "citadel-alb-sg"
  description = "Load balancer: HTTP from the internet"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "citadel-alb-sg" }
}

resource "aws_security_group" "web" {
  name        = "citadel-web-sg"
  description = "Web servers: HTTP from the load balancer only"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "citadel-web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  #checkov:skip=CKV_AWS_260:Public website; the load balancer must accept HTTP from the internet until HTTPS is added
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_web" {
  security_group_id            = aws_security_group.alb.id
  description                  = "HTTP to the web servers"
  referenced_security_group_id = aws_security_group.web.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "web_from_alb" {
  #checkov:skip=CKV_AWS_260:Source is the load balancer security group, not 0.0.0.0/0 (likely a false positive)
  security_group_id            = aws_security_group.web.id
  description                  = "HTTP from the load balancer"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "web_https_out" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS out (Systems Manager and package downloads)"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# ---------- Network ACL for the private subnets (stateless) ----------

locals {
  private_nacl_rules = {
    in_http_a   = { number = 100, egress = false, from = 80, to = 80, cidr = var.public_subnets["a"] }
    in_http_b   = { number = 110, egress = false, from = 80, to = 80, cidr = var.public_subnets["b"] }
    in_return   = { number = 120, egress = false, from = 1024, to = 65535, cidr = "0.0.0.0/0" }
    out_https   = { number = 100, egress = true, from = 443, to = 443, cidr = "0.0.0.0/0" }
    out_reply_a = { number = 110, egress = true, from = 1024, to = 65535, cidr = var.public_subnets["a"] }
    out_reply_b = { number = 120, egress = true, from = 1024, to = 65535, cidr = var.public_subnets["b"] }
  }
}

resource "aws_network_acl" "private" {
  vpc_id     = aws_vpc.main.id
  subnet_ids = [for s in aws_subnet.private : s.id]

  tags = { Name = "citadel-private-nacl" }
}

resource "aws_network_acl_rule" "private" {
  for_each = local.private_nacl_rules

  network_acl_id = aws_network_acl.private.id
  rule_number    = each.value.number
  egress         = each.value.egress
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = each.value.cidr
  from_port      = each.value.from
  to_port        = each.value.to
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id

  # no ingress or egress blocks
  tags = { Name = "citadel-default-locked" }
}
