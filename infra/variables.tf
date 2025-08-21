variable "project_name" {
  type        = string
  description = "Short name for tags/resources"
  default     = "deployableapi"
}

variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-2"
}

# variable "apprunner_cpu" {
#   type        = number
#   description = "vCPU amt"
#   default     = 1024
# }

# variable "apprunner_memory" {
#   type        = number
#   description = "Memory amt"
#   default     = 2048
# }

# variable "apprunner_max_concurrency" {
#   type        = number
#   description = "Requests per instance before scaling"
#   default     = 100
# }

# variable "apprunner_min_size" {
#   type        = number
#   description = "Min no. of instances"
#   default     = 1
# }

# variable "apprunner_max_size" {
#   type        = number
#   description = "Max no. of instances"
#   default     = 1
# }