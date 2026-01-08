variable "schemas" {
  type = map(object({
    database = string
    name     = string
  }))
}
