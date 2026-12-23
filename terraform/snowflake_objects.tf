resource "snowflake_database" "cdebite_database" {
  name         = "cdebite_database"
  is_transient = false
  comment      = "cdebite database for storing data"

  data_retention_time_in_days                   = 10
  max_data_extension_time_in_days               = 20
}

resource "snowflake_schema" "bronze_schema" {
  name     = "bronze_schema"
  database = snowflake_database.cdebite_database.name
  comment  = "bronze schema for initial data ingestion"
}

resource "snowflake_schema" "silver_schema" {
  name     = "silver_schema"
  database = snowflake_database.cdebite_database.name
  comment  = "silver schema for storing transformed data"
}

resource "snowflake_schema" "gold_schema" {
  name     = "gold_schema"
  database = snowflake_database.cdebite_database.name
  comment  = "gold schema for storing aggregated and curated data"
}