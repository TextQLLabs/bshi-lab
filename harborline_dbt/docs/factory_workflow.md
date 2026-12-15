# Extend the reference pipeline

The factory's input is a source schema plus a modeling request. Its output is a
reviewable change containing source registration, SQL, tests, documentation, and
validation evidence. It learns conventions from the existing project.

## Establish the reference

1. Run the reference pipeline and its tests with `dbt build --profiles-dir .`.
2. Show the lineage and inspect `fct_claims`: its grain stays one row per claim
   even when a claim has several payments.
3. Show the corresponding tests and the difference between reported paid
   balances and the payment ledger.

If BigQuery credentials are unavailable, demonstrate parsing, lineage from the
manifest, and code review. BigQuery compilation also requests credentials. Do not
describe a parsed project as a successful warehouse build.

## Introduce a new input

Start with `stg_claims_daily`. It carries the familiar claim fields plus
`_load_ts`, observed as text during inspection. Leave it unmodeled until the demo.
Inspect multiple records and the source's update behavior before deciding whether
this is a full snapshot, append-only history, or a current-state extract.

```bash
refinery --org 'TQL Liberty Mutual' connector db preview 32366 textql-demo.pc_insurance_loss_ratio.stg_claims_daily --max-rows 10
```

Then use this request with the coding agent:

> Add an independent bronze and silver pipeline for stg_claims_daily. Read the
> existing reference models, model descriptions, unit tests, and reconciliation
> tests first. Inspect the actual source schema through Refinery. Reuse the
> project's naming, money conversion, status normalization, grain documentation,
> and test patterns. Examine _load_ts and propose a current-state selection rule
> only after verifying the source's key and update semantics. Preserve the
> reference models so we can compare the pipelines. Add fixtures for a newer
> update, a timestamp tie, a malformed timestamp, and an empty input where those
> cases apply. Flag any financial or identity differences requiring a decision.
> Compile the change, run warehouse checks when authenticated, and summarize the
> actual validation results.

Review the proposed grain and update rule before accepting the generated SQL.
Naming similarity is insufficient evidence for deduplication or row deletion.

## Add payment CDC

Next inspect `stg_claim_payments_cdc`. Its name alone does not establish a CDC
contract. Verify its columns, event identity, ordering, operation codes,
tombstones, and whether records are full images or patches. Then extend the
payment pipeline with tests for late updates, replayed events, and deletes.
Reconcile the resulting current-state payment ledger to the claim fact.

## Optional: legacy onboarding

`lgcy_clm_master` has business claim numbers such as `24PA0000089`, mixed text
dates, and abbreviated codes. `lgcy_pay_hist.CLM_REF` instead contains canonical
IDs such as `CLM-00000019`. These fields are not directly joinable.

A legacy extension must first establish an explicit, tested mapping from business
claim number to canonical claim ID. Do not strip punctuation and assume that
establishes a unique mapping. The inspected cutover log describes the legacy
claim master as frozen at the July 2025 system cutover; do not union it with
current claims and count both representations as separate claims.

## Acceptance checklist

- The source columns, identifier meanings, and table grain are verified.
- New SQL follows the bronze/silver/gold responsibilities.
- Update/delete semantics and ambiguous mappings are stated explicitly.
- Financial events are preserved; payments do not multiply claim balances.
- Tests cover the new behavior and the existing reference tests still pass.
- Validation evidence distinguishes compile checks from warehouse execution.
- Source schemas may be saved; source records and credentials are not committed.
