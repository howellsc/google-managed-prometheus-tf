output "grafana_db_name" {
  value = module.cloud_sql.grafana_db_name
}

output "grafana_db_password" {
  sensitive = true
  value = module.cloud_sql.grafana_db_password
}