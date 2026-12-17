variable "deployment_ip" {
  description = "Trusted public IPv4 address in CIDR notation"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.deployment_ip)) && endswith(var.deployment_ip, "/32")
    error_message = "Use a single public IPv4 address with /32."
  }
}


variable "backend_api_url" {
  description = "HTTPS endpoint of the backend application"
  type        = string
}

variable "sql_admin_name" {
  description = "Microsoft Entra SQL administrator"
  type        = string
}

variable "sql_admin_object_id" {
  description = "Object ID of the SQL administrator"
  type        = string
}

variable "management_ssh_public_key" {
  description = "SSH public key for the management VM"
  type        = string
}
variable "frontend_client_id" {
  description = "Microsoft Entra application client ID"
  type        = string
}
