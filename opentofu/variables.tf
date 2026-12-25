variable "config_pool" {
  description = "Pool for settings / configs / databases."
  type        = string
  default     = "local"
}

variable "bulk_pool" {
  description = "Pool for bulk storage."
  type        = string
  default     = "local"
}

variable "incus_remote" {
  description = "The default remote to use for the Incus provider."
  type        = string
}

variable "lan_bridge" {
  description = "The bridge instances join"
  type        = string
}

variable "incus_address" {
  description = "The address of the Incus remote."
  type        = string
}
