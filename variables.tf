variable "acme_contact" {
  type        = string
  description = "Let's encrypt contact email address"
}

variable "aws_config" {
  type = object({
    accessKeyId      = string
    secretAccessKey  = string
    region           = string
    availabilityZone = string
    baseVpc          = string
    baseSubnet       = string
    eksSgId          = string
    }
  )
  description = "AWS configuration (mutually exclusive with openstack_config parameter)"
  sensitive   = true
  default = {
    accessKeyId      = ""
    secretAccessKey  = ""
    region           = "eu-central-1"
    availabilityZone = "eu-central-1a"
    baseVpc          = "BaseNet"
    baseSubnet       = "BaseSubnetA"
    eksSgId          = ""
  }
}

variable "cert_manager_version" {
  type        = string
  description = "Version of the cert-manager helm chart (v1.22 needs Kubernetes 1.34 or newer). Upgrade an existing install one minor version at a time, on the latest patch of each"
  default     = "v1.22.0"
}

variable "cnpg_version" {
  type        = string
  description = "Version of the CloudNativePG operator helm chart (0.30.0 ships operator 1.31, supported on Kubernetes 1.35 to 1.37). Every operator upgrade restarts the Postgres cluster"
  default     = "0.30.0"
}

variable "cors_whitelist" {
  type        = list(string)
  description = "A list of origins that are authorized to make cross-site HTTP requests"
  default     = []
}

variable "deploy_head_timeout" {
  type        = number
  description = "Timeout for deploying head helm package in seconds"
  default     = 3600
}

variable "deploy_longhorn" {
  type        = bool
  description = "Deploy Longhorn helm package"
  default     = false
}

variable "gen_user_count" {
  type        = number
  description = "Number of local users to generate"
}

variable "git_config" {
  type = object({
    providers            = map(string)
    user                 = string
    ansibleNetworkingUrl = string
    ansibleNetworkingRev = string
    topologyCacheMode    = optional(string, "AGGRESSIVE")
    }
  )
  description = "Git configuration"
  sensitive   = true
  default = {
    providers            = {}
    user                 = "git"
    ansibleNetworkingUrl = "https://github.com/cyberrangecz/ansible-stage-one.git"
    ansibleNetworkingRev = "v2.3.0"
  }
}

variable "grafana_client_secret" {
  type        = string
  description = "Grafana OIDC client secret"
  default     = ""
  sensitive   = true
}

variable "head_host" {
  type        = string
  description = "FQDN/IP address of node/LB, where head services are running"
}

variable "helm_repository" {
  type        = string
  description = "Repository with head helm packages"
  default     = "oci://ghcr.io/cyberrangecz/stable"
}

variable "certs_version" {
  type        = string
  description = "Version of certs helm package"
  default     = "1.0.0"
}

variable "head_version" {
  type        = string
  description = "Version of head helm package (7.0.0 or newer; older charts run their own Redis instead of the Valkey installed by this module)"
  default     = "7.0.0"

  validation {
    condition     = try(tonumber(regex("^v?([0-9]+)\\.", var.head_version)[0]), 0) >= 7
    error_message = "head_version must be 7.0.0 or newer: older head charts run their own Redis instead of the Valkey installed by this module."
  }
}

variable "image_tags" {
  type        = map(string)
  description = "Image tag per head subchart, e.g. { training = \"v3.1.0\" }. A tag can be pinned to a build as \"v3.1.1-dev@sha256:<digest>\". Subcharts left out keep the tag from the head chart."
  default     = {}

  validation {
    condition = alltrue([
      for name, tag in var.image_tags :
      contains(["answers-storage", "frontend", "guacamole-service", "mitre", "sandbox", "training", "user-and-group"], name)
      && can(regex("^v?[0-9]+\\.[0-9]+\\.[0-9]+(-[0-9A-Za-z.-]+)?(@sha256:[a-f0-9]{64})?$", tag))
    ])
    error_message = "image_tags keys must be one of answers-storage, frontend, guacamole-service, mitre, sandbox, training, user-and-group, and each value a version tag such as v3.1.0 or v3.1.1-dev, optionally pinned as <tag>@sha256:<64 hex digest>."
  }
}

variable "gen_users_version" {
  type        = string
  description = "Version of gen-users helm package"
  default     = "1.0.0"
}

variable "postgres_version" {
  type        = string
  description = "Version of postgres helm package"
  default     = "1.0.0"
}

variable "keycloak_operator_version" {
  type        = string
  description = "Version of the official (experimental) Keycloak operator helm chart; also sets the Keycloak server version"
  default     = "26.8.4"
}

variable "keycloak_resource_operator_version" {
  type        = string
  description = "Version of the Hostzero Keycloak operator helm chart (manages realms/clients/users)"
  default     = "0.16.0"
}

variable "openstack_config" {
  type = object({
    authUrl                     = string
    applicationCredentialId     = string
    applicationCredentialSecret = string
    consoleType                 = optional(string)
    }
  )
  description = "OpenStack configuration (mutually exclusive with aws_config parameter)"
  sensitive   = true
  nullable    = false
  default = {
    authUrl                     = ""
    applicationCredentialId     = ""
    applicationCredentialSecret = ""
  }
}

variable "oidc_providers" {
  type = list(object({
    url              = string
    logoutUrl        = string
    clientId         = string
    label            = string
    issuerIdentifier = string
    userInfoUrl      = string
    responseType     = string
    refreshToken     = optional(bool)
    }
  ))
  description = "List of OIDC providers. Set issuerIdentifier and userInfoUrl to empty string if not used."
}

variable "postgres_value_file" {
  type        = string
  description = "File containing Helm values for postgres helm chart"
  default     = "values-postgres.yaml"
}

variable "proxy_host" {
  type        = string
  description = "FQDN/IP address of proxy jump host"
}

variable "proxy_port" {
  type        = string
  description = "SSH Port of proxy jump host"
  default     = "22"
}

variable "proxy_key" {
  type        = string
  description = "Base64 encoded proxy jump ssh private key"
  sensitive   = true
}

variable "proxy_user" {
  type        = string
  description = "Username to access proxy jump instance"
  default     = "ubuntu"
}

variable "reloader_version" {
  type        = string
  description = "Version of the Stakater Reloader helm chart"
  default     = "2.2.21"
}

variable "self_signed" {
  type        = bool
  description = "Use selfsigned certificates instead of Let's Encrypt for fqdn"
  default     = false
}

variable "longhorn_version" {
  type        = string
  description = "Version of the Longhorn helm chart. Longhorn upgrades one minor version at a time: an existing install must step through each minor before reaching this one"
  default     = "1.13.1"
}

variable "netbird_client_management_url" {
  type        = string
  description = "Public URL of the NetBird management server baked into sandbox VMs. Empty disables the sandbox NetBird integration; set, it also turns on VPN access in the frontend."
  default     = ""
}

variable "smtp_config" {
  type = object({
    smtp_server           = string
    smtp_port             = number
    smtp_encryption       = string
    sender_email          = string
    sender_email_password = string
    }
  )
  description = "SMTP configuration for Sandbox Service notificatins"
  sensitive   = true
  default = {
    smtp_server           = ""
    smtp_port             = 25
    smtp_encryption       = ""
    sender_email          = ""
    sender_email_password = ""
  }
  validation {
    condition     = contains(["SSL", "TSL", "INSECURE", ""], var.smtp_config.smtp_encryption)
    error_message = "The connection type must be one of SSL, TSL, INSECURE or empty string."
  }
}

variable "tls_private_key" {
  type        = string
  description = "Base64 encoded tls private key. If not specified, it will be generated."
  default     = ""
  sensitive   = true
}

variable "tls_public_key" {
  type        = string
  description = "Base64 encoded tls public key. If not specified, it will be generated"
  default     = ""
}

variable "users" {
  type = map(
    object({
      iss              = string
      email            = string
      fullName         = string
      givenName        = string
      familyName       = string
      admin            = bool
      keycloakUsername = string
      keycloakPassword = string
      }
  ))
  description = "Dictionary with users, that should be created in CyberRangeCZ Platform. For users from external OIDC providers, set password to empty string."
  sensitive   = true
}

variable "valkey_storage_class" {
  type        = string
  description = "Storage class of the Valkey data volume (empty uses the cluster's default storage class)"
  default     = ""
}

variable "valkey_version" {
  type        = string
  description = "Version of the official Valkey helm chart"
  default     = "1.1.1"
}

variable "value_files" {
  type        = list(string)
  description = "List of files containing Helm values"
  default     = ["values.yaml"]
}
