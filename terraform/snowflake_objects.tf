resource "snowflake_database" "CDEBITE_DATABASE" {
  name         = "cdebite_database"
  is_transient = false
  comment      = "cdebite database for storing data"

  data_retention_time_in_days                   = 10
  max_data_extension_time_in_days               = 20
}

resource "snowflake_schema" "BRONZE_SCHEMA" {
  name     = "bronze_schema"
  database = snowflake_database.CDEBITE_DATABASE.name
  comment  = "bronze schema for initial data ingestion"
}

resource "snowflake_schema" "SILVER_SCHEMA" {
  name     = "silver_schema"
  database = snowflake_database.CDEBITE_DATABASE.name
  comment  = "silver schema for storing transformed data"
}

resource "snowflake_schema" "INTERMEDIATE_SCHEMA" {
  name     = "intermediate_schema"
  database = snowflake_database.CDEBITE_DATABASE.name
  comment  = "intermediate schema for storing transformed  data"
}

resource "snowflake_schema" "GOLD_SCHEMA" {
  name     = "gold_SCHEMA"
  database = snowflake_database.CDEBITE_DATABASE.name
  comment  = "gold schema for storing aggregated and curated data"
}