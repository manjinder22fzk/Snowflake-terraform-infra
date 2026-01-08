
module "rm_dev" {
  source = "../../modules/resource_monitors"

  name         = "RM_DEV"
  credit_quota = 50
}

module "warehouses" {
  source = "../../modules/warehouses"

  resource_monitor_name = module.rm_dev.name

  warehouses = {
    WH_INGEST_DEV = {
      size = "XSMALL"
      auto_suspend_seconds = 60
    }
    WH_TRANSFORM_DEV = {
      size = "SMALL"
      auto_suspend_seconds = 60
    }
  }
}

module "databases" {
  source = "../../modules/databases"
  databases = ["RAW", "SILVER", "GOLD"]
}

module "schemas" {
  source = "../../modules/schemas"

  schemas = {
    raw_raw = { database = "RAW",    name = "RAW"   }
    sil_core = { database = "SILVER", name = "CORE"  }
    gld_marts = { database = "GOLD",  name = "MARTS" }
  }
}

module "roles" {
  source = "../../modules/roles"
  roles  = ["ROLE_LOADER_DEV", "ROLE_DBT_DEV", "ROLE_ANALYST_DEV"]
}
























# module "foundation" {
#   source = "../../modules/snowflake_foundation"

#   env = var.env

#   databases = {
#     raw       = "RAW_${var.env}"
#     analytics = "ANALYTICS_${var.env}"
#   }

#   # Medallion + platform schemas
#   schemas = {
#     "RAW_${var.env}"       = ["LANDING", "BRONZE", "UTIL", "SCHEMACHANGE"]
#     "ANALYTICS_${var.env}" = ["SILVER", "GOLD", "SECURITY", "UTIL"]
#   }

#   warehouses = {
#     load  = "WH_${var.env}_LOAD_XS"
#     dbt   = "WH_${var.env}_DBT_S"
#     bi    = "WH_${var.env}_BI_XS"
#     admin = "WH_${var.env}_ADMIN_XS"
#   }
# }

# module "access" {
#   source = "../../modules/snowflake_access"

#   env = var.env

#   databases = {
#     raw       = "RAW_${var.env}"
#     analytics = "ANALYTICS_${var.env}"
#   }

#   warehouses = {
#     load  = "WH_${var.env}_LOAD_XS"
#     dbt   = "WH_${var.env}_DBT_S"
#     bi    = "WH_${var.env}_BI_XS"
#     admin = "WH_${var.env}_ADMIN_XS"
#   }

#   depends_on = [module.foundation]
# }

# module "governance_masking" {
#   source = "../../modules/governance_masking"

#   env                = var.env
#   analytics_database = "ANALYTICS_${var.env}"

#   # Only these roles see raw PII
#   unmasked_roles = [
#     "R_${var.env}_PLATFORM_ADMIN",
#     "R_${var.env}_TRANSFORM"
#   ]

#   depends_on = [module.foundation, module.access]
# }