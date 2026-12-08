# Washington Mortgage Application Funnel (HMDA 2025)

**Stack:** Snowflake · dbt Cloud · Power BI (live connection to Snowflake) · GitHub

An end-to-end analytics project on public HMDA mortgage data for Washington State. Raw loan application records are loaded into Snowflake, modeled with dbt into a tested county-level funnel mart, and visualized in Power BI connected directly to Snowflake.

![Dashboard](dashboard.png)

## Key findings

- **119,193 applications** (action taken 1–5): Originated 72.1%, Withdrawn 16.1%, Denied 6.8%, Approved but not accepted 2.8%, Incomplete 2.2%.
- **Withdrawals outnumber denials more than 2 to 1.** More applications are lost to borrowers walking away than to lender decisions.
- **King County:** withdrawal rate 17.2% vs denial rate 6.3%; median funded loan $655K.
- **Benton County:** median funded loan $345K and a lower withdrawal rate (13.6%).
- **Pierce County FHA loans:** origination 74.7%, withdrawal 14.9%, denial 7.9%.

## Data model

```
Snowflake raw table (HMDA_WA_2025)
        │
        ▼
stg_hmda__applications   (view)  – type casting, code-to-label mapping, DTI bands
        │
        ├── wa_counties   (seed)  – 39 WA county FIPS codes and names
        ▼
mart_application_funnel  (table) – applications and outcomes by county × loan type
        │
        ▼
Power BI (ODBC, key-pair authentication) – KPI cards, county comparisons, loan type slicer
```

## Data quality

dbt tests run on every build:

- `not_null` and `accepted_values` on `action_taken` (codes 1–8)
- `not_null` on `loan_type_desc` and on mart `applications`
- Singular reconciliation test: originated + approved-not-accepted + denied + withdrawn + incomplete must equal total applications for every row

## Power BI measures

Rates are computed from totals with `DIVIDE`, not by averaging row-level rates:

```DAX
Total Applications = SUM(mart_application_funnel[APPLICATIONS])
Withdrawal Rate    = DIVIDE([Total Withdrawn], [Total Applications])
Denial Rate        = DIVIDE([Total Denied], [Total Applications])
Origination Rate   = DIVIDE([Total Originated], [Total Applications])
```

## Data source

Consumer Financial Protection Bureau (CFPB), Home Mortgage Disclosure Act (HMDA) Loan Application Register, 2025, Washington State.
