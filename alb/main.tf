resource "aws_alb" "alb_module" {
  name            = "${var.project}-${var.function}-${var.environment}"
  subnets         = var.public_subnets
  security_groups = [var.alb_security_group_id]
  idle_timeout    = var.idle_timeout

  access_logs {
    bucket  = var.alb_log_bucket
    prefix  = "${var.project}-${var.function}-${var.environment}/access_logs"
    enabled = true
  }

  connection_logs {
    bucket  = var.alb_log_bucket
    prefix  = "${var.project}-${var.function}-${var.environment}/connection_logs"
    enabled = true
  }

  enable_deletion_protection = true
  drop_invalid_header_fields = true

  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "${var.project}-${var.function}-${var.environment}" }
    )
  )
}

# Can be deleted after https://github.com/nationalarchives/tdr-terraform-modules/tree/TDRD-1405/enable_https_target_group has been merged and deployed
resource "random_string" "alb_prefix" {
  length  = 4
  upper   = false
  special = false
}

resource "aws_alb_target_group_attachment" "alb_module" {
  count            = var.alb_target_type == "instance" ? 1 : 0
  target_group_arn = aws_alb_target_group.alb_module.arn
  target_id        = var.target_id
}

resource "aws_alb_target_group" "alb_module" {
  name_prefix = "${var.project}-"
  port        = var.alb_target_group_port
  protocol    = var.alb_target_group_protocol
  target_type = var.alb_target_type
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  health_check {
    port                = var.health_check_port
    healthy_threshold   = "3"
    interval            = "30"
    protocol            = var.alb_target_group_protocol
    matcher             = var.health_check_matcher
    timeout             = "3"
    path                = "/${var.health_check_path}"
    unhealthy_threshold = var.health_check_unhealthy_threshold
  }
  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "${var.project}-${var.function}-${var.environment}" }
    )
  )
  depends_on = [aws_alb.alb_module]
}

resource "aws_alb_listener" "alb_module" {
  count             = var.own_host_header_only == true ? 0 : 1
  load_balancer_arn = aws_alb.alb_module.id
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = var.certificate_arn

  default_action {
    target_group_arn = aws_alb_target_group.alb_module.id
    type             = "forward"
  }
}

resource "aws_alb_listener" "fixed_response_forbidden" {
  count             = var.own_host_header_only == true ? 1 : 0
  load_balancer_arn = aws_alb.alb_module.id
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = var.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      status_code  = "403"
    }
  }
}

resource "aws_lb_listener_rule" "own_host_header_only" {
  count        = var.own_host_header_only == true ? 1 : 0
  listener_arn = aws_alb_listener.fixed_response_forbidden[count.index].arn
  priority     = 1

  action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.alb_module.arn
  }

  condition {
    host_header {
      values = [var.host]
    }
  }
}

resource "aws_lb_listener_rule" "allow_healthcheck_from_cidrs" {
  count        = length(var.allow_aws_elb_healthcheck_from_cidrs) > 0 && var.own_host_header_only == true ? 1 : 0
  listener_arn = aws_alb_listener.fixed_response_forbidden[count.index].arn
  priority     = 2

  action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.alb_module.arn
  }

  condition {
    http_header {
      http_header_name = "User-Agent"
      values           = ["ELB-HealthChecker/2.0"]
    }
  }

  condition {
    source_ip {
      values = var.allow_aws_elb_healthcheck_from_cidrs
    }
  }
}

resource "aws_alb_listener" "http" {
  count             = var.http_listener == true ? 1 : 0
  load_balancer_arn = aws_alb.alb_module.id
  port              = 80
  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}
