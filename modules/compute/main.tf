# ============================================================================
# LOCALS
# ============================================================================

locals {
  compartment_id                  = var.target_compartment_id
  vcn_id                          = var.vcn_id
  all_cidr                        = "0.0.0.0/0"
  current_time                    = formatdate("YYYYMMDDhhmmss", timestamp())
  display_name                    = "homelab"
  compartment_name                = data.oci_identity_compartment.this.name
  dynamic_group_tenancy_level     = "Allow dynamic-group ${oci_identity_dynamic_group.for_instance.name} to manage all-resources in tenancy"
  dynamic_group_compartment_level = "Allow dynamic-group ${oci_identity_dynamic_group.for_instance.name} to manage all-resources in compartment ${local.compartment_name}"
  num_of_ads                      = length(data.oci_identity_availability_domains.ads.availability_domains)
  ads                             = local.num_of_ads > 1 ? flatten([
                                        for ad_shapes in data.oci_core_shapes.this : [
                                            for shape in ad_shapes.shapes : ad_shapes.availability_domain if shape.name == var.instance_shape
                                        ]
                                    ]) : [for ad in data.oci_identity_availability_domains.ads.availability_domains : ad.name]
}

# ============================================================================
# DATA SOURCES
# ============================================================================

# Get a list of Availability Domains
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_images" "this" {
  compartment_id           = local.compartment_id # Required
  operating_system         = var.image_os         # Optional
  operating_system_version = var.image_os_version # Optional
  shape                    = var.instance_shape   # Optional
  sort_by                  = "TIMECREATED"        # Optional
  sort_order               = "DESC"               # Optional
}

data "oci_core_shapes" "this" {
  count               = local.num_of_ads > 1 ? local.num_of_ads : 0 
  #Required
  compartment_id      = local.compartment_id

  #Optional
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[count.index].name
  image_id            = data.oci_core_images.this.images[0].id
}

data "oci_identity_compartment" "this" {
  id = local.compartment_id
}

# Data source to render the cloud-init template
data "template_file" "cloud_init" {
  template = file("${path.module}/scripts/cloud-init.yaml.tftpl")
  vars = {
    letsencrypt_email = var.letsencrypt_email
    headscale_url     = var.headscale_url
    duc_setup_script  = file("${path.module}/scripts/duc_setup.sh")
    startup_script    = file("${path.module}/scripts/startup.sh")
  }
}

# ============================================================================
# NETWORKING & SECURITY
# ============================================================================

resource "oci_core_network_security_group" "nsg" {
  compartment_id = local.compartment_id                   # Required
  vcn_id         = local.vcn_id                           # Required
  display_name   = "nsg-${local.display_name}" # Optional
  freeform_tags  = var.common_tags
}

resource "oci_core_network_security_group_security_rule" "ingress_ssh" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "INGRESS"                              # Required
  protocol                  = "6"                                    # Required
  source                    = local.all_cidr                         # Required
  source_type               = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  tcp_options {                                                      # Optional
    destination_port_range {                                         # Optional         
      max = "22"                                                     # Required
      min = "22"                                                     # Required
    }
  }
  description = "ssh only allowed" # Optional
}

resource "oci_core_network_security_group_security_rule" "ingress_https" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "INGRESS"                              # Required
  protocol                  = "6"                                    # Required
  source                    = local.all_cidr                         # Required
  source_type               = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  tcp_options {                                                      # Optional
    destination_port_range {                                         # Optional         
      max = "443"                                                    # Required
      min = "443"                                                    # Required
    }
  }
  description = "https port"                                         # Optional
}

resource "oci_core_network_security_group_security_rule" "ingress_http" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "INGRESS"                              # Required
  protocol                  = "6"                                    # Required
  source                    = local.all_cidr                         # Required
  source_type               = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  tcp_options {                                                      # Optional
    destination_port_range {                                         # Optional         
      max = "80"                                                     # Required
      min = "80"                                                     # Required
    }
  }
  description = "http for letsencrypt acme challenges" # Optional
}

resource "oci_core_network_security_group_security_rule" "ingress_icmp_3_4" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "INGRESS"                              # Required
  protocol                  = "1"                                    # Required
  source                    = local.all_cidr                         # Required
  source_type               = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  icmp_options {                                                     # Optional
    type = "3"                                                       # Required
    code = "4"                                                       # Required
  }
  description = "icmp option 1" # Optional
}

resource "oci_core_network_security_group_security_rule" "ingress_icmp_3" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "INGRESS"                              # Required
  protocol                  = "1"                                    # Required
  source                    = "10.0.0.0/16"                          # Required
  source_type               = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  icmp_options {                                                     # Optional
    type = "3"                                                       # Required
  }
  description = "icmp option 2" # Optional
}

resource "oci_core_network_security_group_security_rule" "egress" {
  network_security_group_id = oci_core_network_security_group.nsg.id # Required
  direction                 = "EGRESS"                               # Required
  protocol                  = "6"                                    # Required
  destination               = local.all_cidr                         # Required
  destination_type          = "CIDR_BLOCK"                           # Required
  stateless                 = false                                  # Optional
  description               = "connect to any network"
}

# ============================================================================
# SSH KEY GENERATION
# ============================================================================

# Generate the private and public key pair
resource "tls_private_key" "ssh_keypair" {
  algorithm = "RSA" # Required
  rsa_bits  = 2048  # Optional
}

# ============================================================================
# IAM RESOURCES (INSTANCE PRINCIPAL)
# ============================================================================

resource "oci_identity_dynamic_group" "for_instance" {
  compartment_id = var.tenancy_ocid
  description    = "To Access OCI CLI"
  name           = "${local.display_name}-dynamic-group"
  matching_rule  = "ANY {instance.id = '${oci_core_instance.instance.id}'}"
  freeform_tags  = var.common_tags
}

resource "oci_identity_policy" "dg_manage_all" {
  compartment_id = var.use_tenancy_level_policy ? var.tenancy_ocid : local.compartment_id
  description    = "To Access OCI CLI"
  name           = "${local.display_name}-policy"
  statements     = var.use_tenancy_level_policy ? [local.dynamic_group_tenancy_level] : [local.dynamic_group_compartment_level]
  freeform_tags  = var.common_tags
}

# ============================================================================
# COMPUTE INSTANCE
# ============================================================================

resource "oci_core_instance" "instance" {
  availability_domain  = local.ads[0]
  compartment_id       = local.compartment_id
  shape                = var.instance_shape
  preserve_boot_volume = false
  freeform_tags        = var.common_tags
  display_name         = "vm-${local.display_name}"

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = var.use_reserved_ip ? false : true
    nsg_ids          = [oci_core_network_security_group.nsg.id]
    hostname_label   = local.display_name
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.this.images[0].id
  }

  metadata = {
    ssh_authorized_keys = var.generate_ssh_key_pair ? tls_private_key.ssh_keypair.public_key_openssh : var.ssh_public_key
    user_data           = base64encode(data.template_file.cloud_init.rendered)
    tenancy_id          = var.tenancy_ocid
  }
}

# ============================================================================
# RESERVED PUBLIC IP (OPTIONAL)
# ============================================================================

locals {
  # Determine if we need to create a new reserved IP or use an existing one
  create_new_reserved_ip = var.use_reserved_ip && var.existing_reserved_ip_id == ""
  use_existing_reserved_ip = var.use_reserved_ip && var.existing_reserved_ip_id != ""
}

# Get the VNIC attachments for the instance (needed for both new and existing reserved IPs)
data "oci_core_vnic_attachments" "instance_vnic_attachments" {
  count          = var.use_reserved_ip ? 1 : 0
  compartment_id = local.compartment_id
  instance_id    = oci_core_instance.instance.id
}

# Get the private IPs for the primary VNIC (needed for both new and existing reserved IPs)
data "oci_core_private_ips" "primary_vnic_private_ips" {
  count   = var.use_reserved_ip ? 1 : 0
  vnic_id = data.oci_core_vnic_attachments.instance_vnic_attachments[0].vnic_attachments[0].vnic_id
}

# Create a new reserved public IP (only if not using an existing one)
resource "oci_core_public_ip" "instance_reserved_ip" {
  count          = local.create_new_reserved_ip ? 1 : 0
  compartment_id = local.compartment_id
  lifetime       = "RESERVED"  
  display_name   = "${local.display_name}-reserved-ip"
  private_ip_id  = data.oci_core_private_ips.primary_vnic_private_ips[0].private_ips[0].id
  freeform_tags  = var.common_tags
}

# Manage an existing reserved public IP to assign it to this instance
resource "oci_core_public_ip" "existing_reserved_ip" {
  count          = local.use_existing_reserved_ip ? 1 : 0
  compartment_id = local.compartment_id
  lifetime       = "RESERVED"
  private_ip_id  = data.oci_core_private_ips.primary_vnic_private_ips[0].private_ips[0].id
  freeform_tags  = var.common_tags
  
  # Note: When using this with an existing reserved IP, you need to import it first:
  # terraform import module.compute.oci_core_public_ip.existing_reserved_ip[0] <OCID>
}
