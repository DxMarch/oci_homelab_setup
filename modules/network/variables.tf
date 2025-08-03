variable "target_compartment_id" {
  description = "OCID of the compartment where the VCN is being created"
  type        = string
}

variable "common_tags" {
  description = "Tags"
  type        = map(string)
}

# --------------- Option to use existing VCN and subnet ---------------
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