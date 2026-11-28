variable "environment" {
  description = "dev or prod"
  type        = string
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "location" {
  description = "Azure region (data residency: Germany)"
  type        = string
  default     = "germanywestcentral"
}

variable "project" {
  description = "Short project name used in resource names"
  type        = string
  default     = "dataplat"
}

variable "data_readers_group_object_id" {
  description = "Entra ID group whose members may read curated data"
  type        = string
}

variable "allowed_ip_ranges" {
  description = "Public IP ranges (CIDR) allowed to reach storage and Key Vault, e.g. the office"
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "How long audit logs are kept"
  type        = number
  default     = 30
}

variable "budget_amount_eur" {
  description = "Monthly budget for the resource group; alerts at 80% and 100%"
  type        = number
}

variable "budget_start_date" {
  description = "First day of the first budget month, RFC3339, e.g. 2027-01-01T00:00:00Z"
  type        = string
}

variable "budget_contact_emails" {
  description = "Who receives budget alerts"
  type        = list(string)
}
