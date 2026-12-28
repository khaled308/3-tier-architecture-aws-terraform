## 3 tier architecture using terraform and aws

A VPC with public and private subnets across two availability zones, an application load balancer in
the public subnets, and one autoscaling group per tier: `public-asg` registered behind the ALB and
`private-asg` in the private subnets. Security groups are created per tier and passed to the groups
through the `SG` module.

### Autoscaling

Each autoscaling group carries two scaling policies, `scale_out` (+1 instance) and `scale_in` (-1
instance). A policy on its own does nothing: something has to fire it. Two CloudWatch alarms on the
group's own `CPUUtilization` metric do that, so no agent runs on the instances:

| Signal | Alarm | Action |
| --- | --- | --- |
| average CPU at or above `cpu_high_threshold` (70%) for `evaluation_periods` (2) minutes | `<asg>-cpu-high` | `scale_out` |
| average CPU below `cpu_low_threshold` (30%) for the same window | `<asg>-cpu-low` | `scale_in` |

Both alarms treat missing data as `notBreaching`, so a quiet metric does not scale the group out, and
the policies share `default_cooldown` (300 s) so the group cannot oscillate between two sizes.

The groups use `health_check_type = "ELB"` instead of the default `EC2`. The default only reacts to an
instance being stopped or terminated; with `ELB` the group also replaces an instance the load balancer
reports unhealthy, which is what running a tier behind an ALB is supposed to mean. The target group
health check (path `/`, HTTP, expecting 200) is what that signal comes from, and
`health_check_grace_period` gives a new instance 300 s before its health counts.

The thresholds, the evaluation window, the cooldown and the grace period are module variables, so each
tier can be tuned on its own.

```bash
cd setup
terraform init -backend=false
terraform validate
```
