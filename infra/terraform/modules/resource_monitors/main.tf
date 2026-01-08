resource "snowflake_resource_monitor" "this" {
  name         = var.name
  credit_quota = var.credit_quota

  notify_triggers            = var.notify_triggers
  suspend_triggers           = var.suspend_triggers
  suspend_immediate_triggers = var.suspend_immediate_triggers
}
