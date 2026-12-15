# Harborline modeling factory

Six dbt reference models turn synthetic insurance claims and payments into a
claim fact and a monthly mart. The demo then extends these patterns to a new
extract, using the existing SQL, tests, and model descriptions as its reference.

Source: BigQuery `textql-demo.pc_insurance_loss_ratio`, connector **32366** in
**TQL Liberty Mutual**. All Harborline data is synthetic.

## Reference pipeline

```mermaid
flowchart LR
    claims[(claims)] --> bc[brz_claims]
    payments[(claim_payments)] --> bp[brz_claim_payments]
    bc --> sc[slv_claims]
    bp --> sp[slv_claim_payments]
    sc --> fact[fct_claims]
    sp --> fact
    fact --> mart[mart_claims_monthly]
```

| Layer | Grain | Decisions |
| --- | --- | --- |
| Bronze | Source row | Preserve values and add source relation lineage |
| Silver claims | One claim_id | Normalize strings, statuses, dates, and money |
| Silver payments | One payment_id | Preserve signed corrections and repeated invoice numbers |
| Gold claim fact | One claim_id | Aggregate payments before joining; retain claims with no payments |
| Gold monthly mart | Loss month, line of business, state | Sum current balances by loss-date cohort |

Money is converted from source FLOAT64 to NUMERIC and rounded to cents per row.
The ledger and the claim master's reported paid balances remain separate. They
can differ; this project does not assume matching cutoffs or definitions.
Refunds remain signed. No claim or payment rows are silently deduplicated.

The monthly mart reports **current balances by loss month**. It does not recreate
past reserve snapshots, cash flow by payment month, or an earned-premium loss ratio.

## Local setup

Use Python 3.12 or 3.13. Run these commands inside `harborline_dbt`:

```bash
python3.12 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Edit `.env`. Set a writable billing project, a dataset prefix you own, and the
location of the source dataset. `US` in the example is a placeholder to verify,
not an inspected source-location setting. Source and output datasets must have
compatible BigQuery locations.

```bash
set -a
source .env
set +a
```

The profile uses Google Application Default Credentials:

```bash
gcloud auth application-default login
dbt debug --profiles-dir .
dbt build --profiles-dir .
```

The identity needs source-table read access, permission to run BigQuery jobs,
and permission to create datasets/tables/views in the output project. Refinery's
login does not supply these credentials. See [dbt's BigQuery setup](https://docs.getdbt.com/docs/local/connect-data-platform/bigquery-setup).

dbt's default schema naming isolates outputs using your dataset prefix. With
`DBT_BIGQUERY_DATASET=harborline_ben`, models build in `harborline_ben_bronze`,
`harborline_ben_silver`, and `harborline_ben_gold`. The raw source stays separate.

## Validation

Parse validates project configuration, Jinja references, and test definitions
without a warehouse connection. It still requires the profile environment
variables above. The GitHub Actions workflow runs this check without credentials.

```bash
dbt parse --profiles-dir .
```

Compile renders the model SQL. The BigQuery adapter still requests credentials
with introspection disabled, so run this after configuring authentication:

```bash
dbt compile --profiles-dir . --no-introspect --no-populate-cache --select resource_type:model
```

`dbt build` additionally runs source/key/relationship checks, four unit tests,
and reconciliation tests for claim grain, payment counts and amounts, and monthly
totals. Unit-test fixtures cover signed corrections, repeated invoice numbers,
join fanout, unpaid claims, and loss-month grouping. Native dbt unit tests execute
on BigQuery; parsing or compiling alone does not prove their results.

There is deliberately no incremental reference model yet. The new daily/CDC
inputs require an inspected update key, ordering, and delete contract first.
Read [the factory workflow](docs/factory_workflow.md) for the demo sequence.
