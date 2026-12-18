variable "project_id" {
  description = "The GCP Project ID where resources will be provisioned."
  type        = string
}

variable "region" {
  description = "The GCP region for Apigee, Subnets, and API Hub."
  type        = string
  default     = "us-central1"
}

variable "api_hub_instance_id" {
  description = "The identifier to assign to the API Hub instance (4-40 characters: letters, digits, hyphens, underscores)."
  type        = string
  default     = "eval-api-hub"

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{4,40}$", var.api_hub_instance_id))
    error_message = "api_hub_instance_id must be 4-40 characters containing only letters, digits, hyphens, or underscores."
  }
}
