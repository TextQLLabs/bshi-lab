# Harborline dbt

Read README.md and docs/factory_workflow.md before changing models.

- Source: BigQuery `textql-demo.pc_insurance_loss_ratio`, connector 32366 in
  **TQL Liberty Mutual**, org `4c1c46e8-b003-4d63-b37d-c0071822f696`.
- Use Refinery for source inspection. Pin `--org 'TQL Liberty Mutual'`.
- Bronze preserves source columns and values. Silver handles typing, naming,
  and source-specific normalization. Gold defines analytical grains and measures.
- Build on the six reference models. Keep daily extracts, CDC, legacy tables,
  policies, and other domains unmodeled until the user requests an extension.
- Verify new source columns and grain before writing SQL. A similar column name
  does not establish the same identifier or financial definition.
- Aggregate payment rows to claim grain before joining claims. Preserve signed
  amounts and repeated transactions. Do not invent payment IDs or deduplicate by
  amount, date, invoice, or a hash of nonunique fields.
- Claim master balances and the payment ledger are separate measures. Never
  replace missing source financial values with zero. Zero is appropriate for
  the absence of payment rows on a claim.
- The monthly mart groups current claim balances by loss month. It is not a
  payment-month cash-flow report or a historical reserve snapshot.
- Use native dbt data and unit tests. Keep new business logic in visible SQL.
- Run `dbt parse --profiles-dir .`. With BigQuery authentication, run the compile
  command in README.md and `dbt build --profiles-dir .`. Report which checks ran
  and which require warehouse access.
- Never commit credentials, query results, or customer data. Source schema
  metadata and hand-authored synthetic test cases are safe to commit here.
