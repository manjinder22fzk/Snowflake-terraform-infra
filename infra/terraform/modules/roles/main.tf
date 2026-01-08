resource "snowflake_role" "this" {
  for_each = toset(var.roles)
  name     = each.value
}
