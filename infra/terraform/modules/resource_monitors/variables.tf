variable "name" { type = string }
variable "credit_quota" { type = number }

variable "notify_triggers" { type = number, default = 70 }
variable "suspend_triggers" { type = number, default = 100 }
variable "suspend_immediate_triggers" { type = number, default = 110 }
