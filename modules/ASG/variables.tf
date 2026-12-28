variable "ami" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "user_data" {
  type = string
}

variable "name" {
  type = string
}

variable "asg_identifier_ids" {
  type = list(any)
}

variable "asg_name" {
  type = string
}

variable "target_group_arns" {
  type = list(string)
}
variable "cpu_high_threshold" {
  description = "Average CPU percentage that triggers scale-out"
  type        = number
  default     = 70
}

variable "cpu_low_threshold" {
  description = "Average CPU percentage under which scale-in is allowed"
  type        = number
  default     = 30
}

variable "evaluation_periods" {
  description = "Consecutive one-minute periods a threshold has to hold before the alarm fires"
  type        = number
  default     = 2
}

variable "health_check_grace_period" {
  description = "Seconds a new instance gets before the ELB health check counts against it"
  type        = number
  default     = 300
}

variable "default_cooldown" {
  description = "Seconds between two scaling activities"
  type        = number
  default     = 300
}
