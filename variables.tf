variable "tenancy_ocid" {}
variable "region" {}
variable "compartment_ocid" {}

# ---------- Compute Instance Configuration ----------
variable "instance_shape" {
  description = "Shape of the instance"
  type        = string
}

variable "generate_ssh_key_pair" {
  description = "Auto-generate SSH key pair"
  type        = string
}

variable "ssh_public_key" {
  description = "ssh public key used to connect to the compute instance"
  default     = "" # This value has to be defaulted to blank, otherwise terraform apply would request for one.
  type        = string
}

variable "use_tenancy_level_policy" {
  description = "Compute instance to access all resources at tenancy level"
  type        = bool
}

# Networking

variable "use_existing_vcn" {
  description = "If true, use an existing VCN instead of creating a new one."
  type        = bool
  default     = false
}

variable "existing_vcn_id" {
  description = "The OCID of the existing VCN to use (required if use_existing_vcn is true)."
  type        = string
  default     = ""
}

variable "use_existing_subnet" {
  description = "If true, use an existing subnet instead of creating a new one."
  type        = bool
  default     = false
}

variable "existing_subnet_id" {
  description = "The OCID of the existing subnet to use (required if use_existing_subnet is true)."
  type        = string
  default     = ""
}

variable "use_reserved_ip" {
  description = "If true, create a reserved public IP address."
  type        = bool
  default     = false
}

variable "existing_reserved_ip_id" {
  description = "The OCID of an existing reserved public IP to assign to the instance (optional - leave empty to create a new reserved IP)."
  type        = string
  default     = ""
}

# ---------- Service Configuration ----------

variable "letsencrypt_email" {
  description = "Email address for Let's Encrypt ACME registration."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$", var.letsencrypt_email)) || var.letsencrypt_email == ""
    error_message = "The letsencrypt_email must be a valid email address or empty string."
  }
}

variable "headscale_url" {
  description = "URL for Headscale server."
  type        = string
  default     = ""
}