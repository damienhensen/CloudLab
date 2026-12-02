variable "project_name" {
  type    = string
  default = "cloudlab"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "location" {
  type    = string
  default = "swedencentral"
}

variable "vnet_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "aks_subnet_cidr" {
  type    = string
  default = "10.10.1.0/24"
}

variable "acr_name" {
  type = string
}

variable "vm_size" {
  type    = string
  default = "Standard_B2as_v2"
}

variable "admin_username" {
  type    = string
  default = "cloudlab"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/cloudlab.pub"
}

variable "ssh_source_cidr" {
  type = string
}