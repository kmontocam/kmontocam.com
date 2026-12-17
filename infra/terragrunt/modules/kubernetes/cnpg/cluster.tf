resource "kubectl_manifest" "cnpg" {
  yaml_body = yamlencode({
    apiVersion = "postgresql.cnpg.io/v1"
    kind       = "Cluster"
    metadata = {
      name      = "cnpg"
      namespace = helm_release.main.namespace
    }
    spec = {
      instances             = 1
      imageName             = var.postgres_image
      imagePullPolicy       = "IfNotPresent"
      enableSuperuserAccess = false
      storage = {
        storageClass = "local-path"
        size         = var.storage_size
      }
      monitoring = length(var.database_monitoring_queries) == 0 ? null : {
        customQueriesConfigMap = concat(
          [{ name = "cnpg-default-monitoring", key = "queries" }],
          [for config_map in kubectl_manifest.monitoring_query :
            { name = config_map.name, key = "queries" }
          ]
        )
      }
      postgresql = {
        extensions = [
          {
            name                   = "pgmq"
            image                  = { reference = var.pgmq_image }
            extension_control_path = ["usr/share/postgresql/18"]
          },
          {
            name  = "pgvector"
            image = { reference = var.pgvector_image }
          },
        ]
        pg_hba = concat(
          [for database, roles in var.database_roles :
            "host ${database} ${join(",", roles)} all scram-sha-256"
          ],
          ["host all all all reject"]
        )
      }
    }
  })
  server_side_apply = true

  lifecycle {
    prevent_destroy = true
  }
}
