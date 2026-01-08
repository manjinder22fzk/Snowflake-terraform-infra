resource "snowflake_database" "this" {
  for_each = toset(var.databases)
  name     = each.value
}
