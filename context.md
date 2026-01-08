# Project Context: Near Real-Time Customer 360 on Snowflake

## 1. High-Level Objective

This project builds a **near real-time, enterprise-grade Customer 360 data platform** on Snowflake.

The goal is to unify customer, order, and payment data into a **single trusted analytical model** that supports:
- Reliable analytics
- Business reporting
- Downstream consumption
- Long-term scalability

This is **not a toy or learning-only project**.
All design, naming, code quality, and architecture must reflect **best practices used at large, mature data organizations**.

---

## 2. Core Design Principles

The system must strictly follow:

- Medallion Architecture (Bronze → Silver → Gold)
- Near real-time processing using **Snowflake Dynamic Tables**
- Transformation logic managed via **dbt Core**
- Infrastructure provisioned using **Snowflake Terraform (IaC)**
- Fully parameterized environments (dev / stage / prod)
- Idempotent, deterministic, and reproducible pipelines
- Clear ownership, documentation, and separation of concerns

Avoid:
- UI-driven Snowflake configuration
- Hardcoded environment values
- One-off scripts
- Manual operational steps

Everything must be codified.

---

## 3. Data Characteristics

### Source Layer (Raw)

- Data arrives continuously into Snowflake
- Three core raw tables:
  - `raw.customer`
  - `raw.orders`
  - `raw.payments`

Characteristics:
- Possible duplicates
- Late arriving data
- Schema drift may occur
- Data must be treated as **append-only events**

Raw data is **never modified in place**.

## 4. Raw Layer Table Structures

The raw layer represents **immutable source events** ingested continuously.
These tables are append-only and may contain duplicates, late arrivals, or partial updates.

No business logic is applied at this stage.

---

### raw.customer

Grain:
- One record per customer event (insert/update from source)

Purpose:
- Capture customer profile changes over time

Columns:

| Column Name           | Data Type        | Description |
|----------------------|------------------|-------------|
| customer_id          | VARCHAR          | Natural customer identifier from source |
| first_name           | VARCHAR          | Customer first name |
| last_name            | VARCHAR          | Customer last name |
| email                | VARCHAR          | Customer email address |
| phone_number         | VARCHAR          | Customer phone number |
| date_of_birth        | DATE             | Date of birth |
| address_line_1       | VARCHAR          | Primary address |
| address_line_2       | VARCHAR          | Secondary address |
| city                 | VARCHAR          | City |
| state                | VARCHAR          | State / province |
| country              | VARCHAR          | Country |
| postal_code          | VARCHAR          | Postal / ZIP code |
| customer_status      | VARCHAR          | Status from source (active, inactive, etc.) |
| source_updated_at    | TIMESTAMP        | Last update timestamp from source system |
| source_created_at    | TIMESTAMP        | Creation timestamp from source system |
| ingestion_ts         | TIMESTAMP        | Timestamp when record landed in Snowflake |
| source_system        | VARCHAR          | Source system identifier |
| record_hash          | VARCHAR          | Hash of business columns for deduplication |

Notes:
- Multiple records per customer_id are expected
- record_hash is used to detect identical duplicates
- source_updated_at may arrive out of order

---

### raw.orders

Grain:
- One record per order event

Purpose:
- Capture order lifecycle events

Columns:

| Column Name           | Data Type        | Description |
|----------------------|------------------|-------------|
| order_id             | VARCHAR          | Natural order identifier |
| customer_id          | VARCHAR          | Customer identifier |
| order_status         | VARCHAR          | Order status (created, shipped, cancelled, etc.) |
| order_amount         | NUMBER(18,2)     | Total order amount |
| currency             | VARCHAR          | Currency code |
| order_created_at     | TIMESTAMP        | Order creation timestamp |
| order_updated_at     | TIMESTAMP        | Order update timestamp |
| shipping_address     | VARCHAR          | Shipping address |
| billing_address      | VARCHAR          | Billing address |
| ingestion_ts         | TIMESTAMP        | Timestamp when record landed in Snowflake |
| source_system        | VARCHAR          | Source system identifier |
| record_hash          | VARCHAR          | Hash of business columns for deduplication |

Notes:
- Orders may be updated multiple times
- order_status changes should be preserved historically
- ingestion order is not guaranteed

---

### raw.payments

Grain:
- One record per payment transaction event

Purpose:
- Capture financial transactions tied to orders

Columns:

| Column Name           | Data Type        | Description |
|----------------------|------------------|-------------|
| payment_id           | VARCHAR          | Natural payment identifier |
| order_id             | VARCHAR          | Associated order ID |
| customer_id          | VARCHAR          | Customer identifier |
| payment_method       | VARCHAR          | Payment method (card, wallet, etc.) |
| payment_status       | VARCHAR          | Payment status (authorized, captured, failed, refunded) |
| payment_amount       | NUMBER(18,2)     | Payment amount |
| currency             | VARCHAR          | Currency code |
| transaction_reference| VARCHAR          | External payment reference |
| payment_created_at   | TIMESTAMP        | Payment initiation time |
| payment_updated_at   | TIMESTAMP        | Payment status update time |
| ingestion_ts         | TIMESTAMP        | Timestamp when record landed in Snowflake |
| source_system        | VARCHAR          | Source system identifier |
| record_hash          | VARCHAR          | Hash of business columns for deduplication |

Notes:
- Multiple payment attempts per order are expected
- Status transitions must be preserved
- Refunds appear as separate events


---

## 4. Medallion Architecture Responsibilities

### 🥉 Bronze Layer
Purpose:
- Deduplicate raw data
- Preserve event history
- No business logic

Rules:
- One-to-one mapping with raw tables
- Minimal transformations
- Deterministic deduplication strategy
- Near real-time dynamic tables

Example responsibilities:
- Remove exact duplicates
- Keep latest record per natural key using ingestion timestamps
- Standardize metadata columns (load_ts, source, etc.)

---

### 🥈 Silver Layer
Purpose:
- Clean, conform, and model data
- Apply business logic
- Prepare data for analytics

Rules:
- Proper typing
- Consistent naming
- Referential integrity
- Surrogate keys where required
- Business rules documented

Example responsibilities:
- Customer normalization
- Order enrichment
- Payment status resolution
- Handling late-arriving facts

---

### 🥇 Gold Layer
Purpose:
- Business-facing analytical models
- Aggregations and metrics
- Customer 360 view

Rules:
- Stable contracts
- Designed for BI & consumption
- Clear grain definition
- No raw joins downstream

Example models:
- customer_360
- customer_lifetime_value
- order_metrics
- payment_summary

---

## 5. Technology Stack

### Snowflake
- Dynamic Tables for near real-time processing
- Separate warehouses per workload
- Environment-specific databases & schemas
- RBAC enforced

### dbt Core
- Used only for transformations
- Models aligned to medallion layers
- Jinja used for:
  - Macros
  - Reusable logic
  - Environment parameterization
- Tests are mandatory (not optional)

### Terraform (Snowflake Provider)
- Manages:
  - Databases
  - Schemas
  - Warehouses
  - Roles
  - Grants
  - Resource monitors
- No Snowflake UI changes allowed
- Everything must be importable & reproducible

### CI/CD
- Git-based workflow
- Automated validation
- dbt run/test via pipeline
- Terraform plan/apply controlled per environment

---

## 6. Environments

Environments:
- dev
- stage
- prod

Rules:
- No shared objects across environments
- Environment isolation enforced
- Naming conventions include environment suffix/prefix
- Parameterized configs using variables and Jinja

---

## 7. Naming Conventions

### Databases
- `raw_<env>`
- `bronze_<env>`
- `silver_<env>`
- `gold_<env>`

### Schemas
- Domain-based (e.g., `customer`, `orders`, `payments`)

### Tables / Models
- snake_case only
- Clear business meaning
- Avoid abbreviations

### dbt Models
- bronze__*
- silver__*
- gold__*

---

## 8. Folder Structure Expectations

The project follows a **clear separation of concerns**:

- `/terraform`
  - Snowflake infra
  - Roles, grants, warehouses
- `/dbt`
  - Models organized by medallion layer
  - Macros
  - Tests
- `/ci`
  - Pipeline configs
- `/docs`
  - Architecture & decisions
- `/done.md`
  - Progress tracking

Cursor must **not** collapse or blur these boundaries.

---

## 9. How Cursor Should Assist (IMPORTANT)

Cursor should behave as:

- A **senior data engineer at a large company**
- Conservative with changes
- Opinionated toward best practices
- Explicit about trade-offs
- Never assume shortcuts

Cursor must:
- Ask clarifying questions when ambiguity exists
- Follow medallion responsibilities strictly
- Prefer maintainability over cleverness
- Keep code readable and reviewable
- Add comments where decisions matter

Cursor must NOT:
- Suggest UI-based Snowflake changes
- Hardcode environment values
- Skip testing
- Mix infra and transformation logic

---

## 10. Project Phases

We proceed strictly in this order:

1. **Snowflake Infrastructure via Terraform**
2. **dbt Project Setup & Models**
3. **CI/CD Pipeline Integration**

No phase skipping.

---

## 11. Progress Tracking

The file `done.md` is the **single source of truth** for project progress.

Rules:
- Update `done.md` on every completed step
- Keep entries concise but explicit
- Never delete history

---

## 12. Quality Bar

Assume:
- Code will be reviewed by senior engineers
- This project could be used as:
  - Interview material
  - Portfolio
  - Internal production template

Everything should feel **boring, predictable, and reliable**.

That is the goal.
