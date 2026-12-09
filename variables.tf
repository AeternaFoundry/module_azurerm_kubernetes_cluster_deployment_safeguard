variable "kubernetes_cluster_deployment_safeguards" {
  description = <<EOT
Map of kubernetes_cluster_deployment_safeguards, attributes below
Required:
    - kubernetes_cluster_id
    - level
Optional:
    - excluded_namespaces
    - pod_security_standards_level
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    kubernetes_cluster_id        = string
    level                        = string
    excluded_namespaces          = optional(list(string))
    pod_security_standards_level = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_cluster_deployment_safeguards : (
        contains(["Enforce", "Warn"], v.level)
      )
    ])
    error_message = "must be one of: Enforce, Warn"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_cluster_deployment_safeguards : (
        v.excluded_namespaces == null || (alltrue([for x in v.excluded_namespaces : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_cluster_deployment_safeguards : (
        v.pod_security_standards_level == null || (contains(["Baseline", "Privileged", "Restricted"], v.pod_security_standards_level))
      )
    ])
    error_message = "must be one of: Baseline, Privileged, Restricted"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

