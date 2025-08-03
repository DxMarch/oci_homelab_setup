variable "tenancy_ocid" {}
variable "region" {}

# ---------- Compute instance Configuration ----------

variable "target_compartment_id" {
  description = "OCID of the compartment where the compute is being created"
  type        = string
}

variable "vcn_id" {
  description = "VCN OCID where the instance is going to be created"
  type        = string
}

variable "subnet_id" {
  description = "Subnet OCID where the instance is going to be created"
  type        = string
}

variable "image_os" {
  default = "Canonical Ubuntu"
}

variable "image_os_version" {
  default = "24.04 Minimal"
}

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
  type        = string
}

variable "use_tenancy_level_policy" {
  description = "Compute instance to access all resources at tenancy level"
  type        = bool
}

variable "common_tags" {
  description = "Tags"
  type        = map(string)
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

# ---------- Headscale Configuration ----------
variable "letsencrypt_email" {
  description = "Email address for Let's Encrypt ACME registration."
  type        = string
}

variable "headscale_url" {
  description = "URL for Headscale server."
  type        = string
}