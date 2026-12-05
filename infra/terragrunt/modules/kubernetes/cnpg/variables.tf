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
