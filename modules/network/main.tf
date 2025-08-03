locals {
  compartment_id    = var.target_compartment_id
  display_name      = "homelab"
  vcn_dns_label     = "homelab"
  subnet_dns_label  = "homelabpubl"
  vcn_cidr_block    = "10.0.0.0/16"
  subnet_cidr_block = "10.0.1.0/24"
  all_cidr          = "0.0.0.0/0"

  vcn_id    = var.use_existing_vcn ? var.existing_vcn_id : oci_core_vcn.this[0].id
  subnet_id = var.use_existing_subnet ? var.existing_subnet_id : oci_core_subnet.regional_sn[0].id
}

# -------------- VCN --------------
# conditionally created
resource "oci_core_vcn" "this" {
  count          = var.use_existing_vcn ? 0 : 1
  compartment_id = local.compartment_id
  cidr_block     = local.vcn_cidr_block
  display_name   = "vcn-${local.display_name}"
  dns_label      = local.vcn_dns_label
  freeform_tags  = var.common_tags
}


# ---------- Internet Gateway ----------
# To connect to compute instance - internet gateway is for the VCN
resource "oci_core_internet_gateway" "ig" {
  count          = var.use_existing_vcn ? 0 : 1
  compartment_id = local.compartment_id                     # Required
  vcn_id         = local.vcn_id                             # Required
  display_name   = "${local.display_name}-internet-gateway" # Optional
  freeform_tags  = var.common_tags
}

# -------------- Route Table --------------
resource "oci_core_route_table" "rt" {
  count          = var.use_existing_vcn ? 0 : 1
  compartment_id = local.compartment_id
  vcn_id         = local.vcn_id
  display_name   = "${local.display_name}-route-table"
  route_rules {
    destination       = local.all_cidr
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.ig[0].id
  }
  freeform_tags = var.common_tags
}

# -------------- Subnet --------------
# conditionally created
resource "oci_core_subnet" "regional_sn" {
  count             = var.use_existing_subnet ? 0 : 1
  cidr_block        = local.subnet_cidr_block        # Required
  compartment_id    = var.target_compartment_id      # Required
  vcn_id            = local.vcn_id                   # Required
  # RT Optional - But Required in this case to associate the above created Route table
  route_table_id    = var.use_existing_vcn ? null : oci_core_route_table.rt[0].id     
  display_name      = "sn-web-publ"     # Optional
  dns_label         = local.subnet_dns_label         # Optional
  freeform_tags     = var.common_tags
}
