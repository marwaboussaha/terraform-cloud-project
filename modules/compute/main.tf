data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}
resource "aws_launch_template" "this" {
  name_prefix   = "${var.name}-"
  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type
  network_interfaces {
    device_index                = 0
    associate_public_ip_address = false
    security_groups             = [var.sg]
  }
  block_device_mappings {
    device_name = data.aws_ami.al2023.root_device_name
    ebs {
      encrypted             = true
      volume_type           = "gp3"
      volume_size           = 20
      delete_on_termination = true
    }
  }
  iam_instance_profile { name = var.profile }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
  tag_specifications {
    resource_type = "instance"
    tags          = merge(var.common_tags, { Name = var.name })
  }
  tag_specifications {
    resource_type = "volume"
    tags          = merge(var.common_tags, { Name = var.name })
  }
  user_data = base64encode(templatefile("${path.module}/user-data.sh.tftpl", {
    region = var.region, image = var.image, db_host = var.db_host, db_secret = var.db_secret, app_secret = var.app_secret, bucket = var.bucket, alb_dns = var.alb_dns, enable_https = var.enable_https, domain_name = var.domain_name
  }))
}
resource "aws_autoscaling_group" "this" {
  name                      = var.name
  min_size                  = var.min_size
  desired_capacity          = var.min_size
  max_size                  = var.max_size
  vpc_zone_identifier       = var.subnets
  target_group_arns         = [var.target_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 600
  launch_template {
    id      = aws_launch_template.this.id
    version = tostring(aws_launch_template.this.latest_version)
  }
  instance_refresh {
    strategy = "Rolling"
    preferences { min_healthy_percentage = 100 }
  }
  dynamic "tag" {
    for_each = merge(var.common_tags, { Name = var.name })
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
  lifecycle {
    ignore_changes = [desired_capacity]
    precondition {
      condition     = var.max_size >= var.min_size
      error_message = "Maximum capacity must be at least minimum capacity."
    }
  }
}
resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.name}-cpu"
  autoscaling_group_name = aws_autoscaling_group.this.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification { predefined_metric_type = "ASGAverageCPUUtilization" }
    target_value = 50
  }
}
