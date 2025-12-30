# Bucket Name
variable "my_bucket" {
  type        = string
  description = "Name of the S3 bucket"
  default     = "shahid-chicken-bucket-001"
}

# Versioning Stats
variable "versioning_status" {
  type        = string
  description = "S3 bucket versioning status (Enabled or Suspended)"
  default     = "Suspended"

  validation {
    condition     = contains(["Enabled", "Suspended"], var.versioning_status)
    error_message = "versioning_status must be either 'Enabled' or 'Suspended'"
  }
}

# Tags
variable "common_tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
}