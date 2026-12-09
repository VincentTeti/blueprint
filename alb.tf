# The load balancer bills hourly, disable it with enable_alb = false.

resource "aws_lb" "web" {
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
  count = var.enable_alb ? 1 : 0

  load_balancer_arn = aws_lb.web[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web[0].arn
  }
}
