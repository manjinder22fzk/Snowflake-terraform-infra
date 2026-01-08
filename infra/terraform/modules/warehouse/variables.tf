variable "warehouses" {
  type = map(object({
    size                 = string
    auto_suspend_seconds = number
  }))
}

variable "resource_monitor_name" {
  type    = string
  default = null
}
