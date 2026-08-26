# ==============================================================================
# 7. CLOUD SQL POSTGRES HA (Grafana Backend)
# ==============================================================================
resource "google_sql_database_instance" "grafana_db" {
  name             = "${var.name}-grafana-ha-postgres"
  database_version = "POSTGRES_16"
  region           = var.region

  # Ensure VPC peering completes before creating the DB
  depends_on = [var.private_vpc_connection_id]

  settings {
    # tier              = "db-custom-2-7680" # 2 vCPU, 7.5GB RAM
    edition           = "ENTERPRISE"
    tier              = "db-f1-micro"
    availability_type = "ZONAL"
    # availability_type = "REGIONAL" # <--- Makes the DB High Availability (HA)

    ip_configuration {
      ipv4_enabled                                  = false # Disable public IP
      private_network                               = var.vpc_name
      enable_private_path_for_google_cloud_services = true
    }
  }

  deletion_protection = false
}

resource "google_sql_database" "grafana" {
  name     = "${var.name}-grafana"
  instance = google_sql_database_instance.grafana_db.name
}

resource "random_password" "grafana_db_password" {
  length  = 16
  special = false
}

resource "google_sql_user" "grafana_user" {
  name     = "grafana"
  instance = google_sql_database_instance.grafana_db.name
  password = random_password.grafana_db_password.result
}

resource "google_sql_user" "grafana_user_ro" {
  name     = "grafana-ro"
  instance = google_sql_database_instance.grafana_db.name
  password = "grafana-ro"
  database_roles = ["cloudsqlsuperuser"]
}

# resource "random_password" "postgres_admin_password" {
#   length  = 16
#   special = false
# }
#
# resource "google_sql_user" "postgres_admin" {
#   name     = "postgres"
#   instance = google_sql_database_instance.grafana_db.name
#   password = random_password.postgres_admin_password.result
# }
