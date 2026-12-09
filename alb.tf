resource "aws_lb" "web" {
  #checkov:skip=CKV_AWS_91:Access logs need an S3 bucket; stretch goal
  #checkov:skip=CKV_AWS_150:Lab must be destroyable with terraform destroy
  #checkov:skip=CKV2_AWS_28:WAF is a stretch goal
  #checkov:skip=CKV2_AWS_20:No HTTPS yet, so nothing to redirect to; stretch goal
  count = var.enable_alb ? 1 : 0

  name                       = "citadel-alb"
  load_balancer_type         = "application"
  internal                   = false
  security_groups            = [aws_security_group.alb.id]
  subnets                    = [for s in aws_subnet.public : s.id]
  drop_invalid_header_fields = true
  enable_deletion_protection = false

  tags = { Name = "citadel-alb" }
}

resource "aws_lb_target_group" "web" {
  #checkov:skip=CKV_AWS_378:Traffic stays inside the VPC; HTTPS to the targets is a stretch goal
  count = var.enable_alb ? 1 : 0

  name     = "citadel-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path = "/"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  for_each = { for k, v in aws_instance.web : k => v if var.enable_alb }

  target_group_arn = aws_lb_target_group.web[0].arn
  target_id        = each.value.id
  port             = 80
}

resource "aws_lb_listener" "http" {
  #checkov:skip=CKV_AWS_2:No domain or certificate yet; HTTPS is a stretch goal
  #checkov:skip=CKV_AWS_103:TLS version only applies to an HTTPS listener
  count = var.enable_alb ? 1 : 0

  load_balancer_arn = aws_lb.web[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web[0].arn
  }
}
