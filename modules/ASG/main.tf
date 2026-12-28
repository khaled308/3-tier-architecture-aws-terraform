resource "aws_launch_configuration" "launch_config" {
  name            = var.name
  image_id        = var.ami
  instance_type   = var.instance_type
  security_groups = [var.security_group_id]
  user_data       = var.user_data

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "asg" {
  name                 = var.asg_name
  desired_capacity     = 2
  max_size             = 5
  min_size             = 2
  vpc_zone_identifier  = var.asg_identifier_ids
  launch_configuration = aws_launch_configuration.launch_config.id
  target_group_arns    = var.target_group_arns

  # The default is "EC2", which only reacts to an instance being stopped or
  # terminated. With "ELB" the group also replaces an instance the load
  # balancer reports as failing its health check, which is what "the tier runs
  # behind an ALB" is supposed to mean.
  health_check_type         = "ELB"
  health_check_grace_period = var.health_check_grace_period
  default_cooldown          = var.default_cooldown
}

resource "aws_autoscaling_policy" "scale_out" {
  name                   = "${var.asg_name}-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.asg.name
  cooldown               = var.default_cooldown
}

resource "aws_autoscaling_policy" "scale_in" {
  name                   = "${var.asg_name}-scale-in"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.asg.name
  cooldown               = var.default_cooldown
}

# A scaling policy is inert on its own: nothing calls it. These two alarms are
# the trigger. Average CPU over the group is the metric the group publishes
# itself, so no agent is needed on the instances.
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.asg_name}-cpu-high"
  alarm_description   = "Average CPU on ${var.asg_name} stayed at or above ${var.cpu_high_threshold}%: add an instance."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.cpu_high_threshold
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.asg.name
  }

  alarm_actions = [aws_autoscaling_policy.scale_out.arn]
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.asg_name}-cpu-low"
  alarm_description   = "Average CPU on ${var.asg_name} stayed below ${var.cpu_low_threshold}%: remove an instance."
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.cpu_low_threshold
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.asg.name
  }

  alarm_actions = [aws_autoscaling_policy.scale_in.arn]
}
