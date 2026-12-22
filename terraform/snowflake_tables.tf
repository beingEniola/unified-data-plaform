resource "snowflake_table" "Users" {
  database = snowflake_schema.bronze_schema.database
  schema   = snowflake_schema.bronze_schema.name
  name     = "BRONZE_LAYER_TABLE"

  column {
    name = "user_id"
    type = "VARCHAR"
  }

  column {
    name = "full_name"
    type = "VARCHAR"
  }

  column {
    name = "email"
    type = "VARCHAR"
  }

  column {
    name = "phone_number"
    type = "VARCHAR"
  }

  column {
    name = "city"
    type = "VARCHAR"
  }

  column {
    name = "signup_at"
    type = "VARCHAR"
  }

  column {
    name = "account_status"
    type = "VARCHAR"
  }

  column {
    name = "updated_at"
    type = "VARCHAR"
  }

}

