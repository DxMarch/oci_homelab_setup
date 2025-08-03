locals {
  common_tags = {
    Reference = "homelab"
  }
}

module "network" {
  source                = "./modules/network"
  target_compartment_id = var.compartment_ocid
  common_tags           = local.common_tags
  use_existing_vcn      = var.use_existing_vcn
  existing_vcn_id       = var.existing_vcn_id
  use_existing_subnet   = var.use_existing_subnet
  existing_subnet_id    = var.existing_subnet_id
}

module "compute" {
  source                   = "./modules/compute"
  region                   = var.region
  tenancy_ocid             = var.tenancy_ocid
  target_compartment_id    = var.compartment_ocid
  vcn_id                   = module.network.vcn_id
  subnet_id                = module.network.subnet_id
  instance_shape           = var.instance_shape
  generate_ssh_key_pair    = var.generate_ssh_key_pair
  ssh_public_key           = var.ssh_public_key
  use_tenancy_level_policy = var.use_tenancy_level_policy
  common_tags              = local.common_tags
  use_reserved_ip          = var.use_reserved_ip
  existing_reserved_ip_id  = var.existing_reserved_ip_id
  # Service Configuration
  letsencrypt_email        = var.letsencrypt_email
  headscale_url            = var.headscale_url
}