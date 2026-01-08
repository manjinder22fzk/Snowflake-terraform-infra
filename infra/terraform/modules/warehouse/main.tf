resource "snowflake_warehouse" "this" {
  for_each = var.warehouses

  name           = each.key
  warehouse_size = each.value.size
  auto_suspend   = each.value.auto_suspend_seconds
  auto_resume    = true
  initially_suspended = true

  # optional cost control
  resource_monitor = var.resource_monitor_name
}
