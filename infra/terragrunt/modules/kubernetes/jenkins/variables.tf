variable "chart_version" {
  description = "Pinned upstream Jenkins Helm chart version."
  type        = string
}

variable "values" {
  description = "Helm values for the Jenkins controller and agents."
  type        = string
}
