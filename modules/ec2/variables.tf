variable "ami_id" {}
variable "instance_type" {}
variable "key_name" {}

variable "tags" {
  type = map(string)
}

variable "user_data" {
  description = "User data script"
  default     = ""
}
