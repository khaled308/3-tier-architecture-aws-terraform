output "auto_scaling_group_name" {
  description = "Auto scaling group name"
  value = aws_autoscaling_group.asg.name
}
output "scale_out_alarm_arn" {
  description = "CloudWatch alarm that scales the group out"
  value       = aws_cloudwatch_metric_alarm.cpu_high.arn
}

output "scale_in_alarm_arn" {
  description = "CloudWatch alarm that scales the group in"
  value       = aws_cloudwatch_metric_alarm.cpu_low.arn
}
