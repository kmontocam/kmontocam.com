variable "chart_version" {
  description = "CloudNativePG chart version."
  type        = string
  nullable    = false
}

variable "operator_values" {
  description = "Helm values for the existing CloudNativePG operator."
  type        = string
  nullable    = false
}

variable "database_monitoring_queries" {
  description = "CloudNativePG monitoring query YAML keyed by ConfigMap name."
  type        = map(string)
  default     = {}
}

variable "database_roles" {
  description = "PostgreSQL logins allowed over the network for each database."
  type        = map(list(string))

  validation {
    condition = alltrue([
      for database, roles in var.database_roles :
      length(roles) > 0 && alltrue([
        for name in concat([database], roles) :
        can(regex("^[a-z_][a-z0-9_]*$", name)) && !contains(["all", "sameuser", "samerole", "samegroup", "replication"], name)
      ])
    ])
    error_message = "Use explicit database and role names in the access rules."
  }
}

variable "pgmq_image" {
  description = "PGMQ extension image for PostgreSQL 18."
  type        = string
}

variable "pgvector_image" {
  description = "pgvector extension image for PostgreSQL 18."
  type        = string
}

variable "postgres_image" {
  description = "CloudNativePG PostgreSQL image."
  type        = string
}

variable "storage_size" {
  description = "Shared capacity request for PostgreSQL data and WAL."
  type        = string
}
