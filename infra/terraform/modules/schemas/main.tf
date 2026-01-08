resource "snowflake_schema" "this" {
  for_each = var.schemas

  database = each.value.database
  name     = each.value.name

  # enterprise style: schema owner manages grants
  with_managed_access = true
}
