# Strict STE Examples

> **Illustrative notice (`[STE-42]`):** Every example below is illustrative, written to demonstrate Strict STE formatting and rules. None of these examples are recorded production logs or benchmark outputs.

Strict STE applies hard 20-word (procedure) and 25-word (descriptive) targets, active voice, imperative steps, explicit articles, no contractions, single-term consistency, and the scoped agent-supervision extensions (`Question:`, structured observations, risk-inflation guard). See `references/asd-ste100.md` for full rules.

---

## Example 1: Config-Loading Observation (Adapted Upstream Example)

**Traces:** `[STE-40]`, `[STE-41]`, `[STE-42]`, `[STE-33]` to `[STE-35]`, `[STE-20]`

*(Context for this example: a file check confirmed `conf/app.json` is missing.)*

### Before (verbose and hedged)

> I noticed that there might potentially be a problem with how the config is being loaded, which could possibly cause some issues down the line, so it may be worth taking a look when you get a chance.

### After (Strict STE)

- `Result:` The config file does not load.
- `Severity:` medium
- `Cause:` The path `conf/app.json` does not exist.
- `Action:` Create `conf/app.json`.

### Why it changed

- Replaces stacked hedging (`might potentially`, `could possibly`, `may be worth`) with the observed fact and a calibrated severity.
- Aligns the optional `Cause:` field explicitly with the 3-part core schema (`Result:`, `Severity:`, `Action:`). Include `Cause:` only when verified. If you have not checked the path yet, write `Cause: Unknown (path not verified).`
- Fixes the upstream example's dual action (`Create the file, or change the path.`) into one concrete action (`[STE-20]`). If the user must choose between creating the file and updating the path, ask with `Question:` instead.

---

## Example 2: Multi-Step Procedure with Warning Before Step

**Traces:** `[STE-15]`, `[STE-18]`, `[STE-20]`, `[STE-21]`, `[STE-22]`

### Before (compound steps, warning buried after command)

> Great question! To reset the staging database cleanly, you'll want to stop the API server first and also export a backup snapshot before going ahead and running the drop-and-migrate command (`npm run db:reset --env=staging`). Just a heads up that this wipes all staging rows permanently, so make sure nobody is testing there! After that, start the server again and run the health check endpoint to confirm it's back up.

### After (Strict STE)

Reset the staging database with these steps.

1. Stop the staging API server.
2. Export a backup snapshot of the staging database.

WARNING: Step 3 deletes all rows in the staging database permanently. Confirm that no test run uses staging before you run Step 3.

3. Run `npm run db:reset --env=staging`.
4. Start the staging API server.
5. Call the health check endpoint to confirm the server responds.

### Why it changed

- Strips filler (`Great question!`, `you'll want to`, `going ahead and`).
- Splits compound sentences into numbered, imperative, single-action steps (each 10 words or fewer).
- Moves the warning **immediately before** Step 3 instead of after it, names the trigger, and states the consequence (two sentences, 11 and 12 words).
- Preserves `npm run db:reset --env=staging` verbatim.

---

## Example 3: Incident Report with High / Medium / Low Severity Calibration

**Traces:** `[STE-33]` to `[STE-39]`

### Before (severity inflation and mixed facts)

> Everything looks pretty concerning right now! The checkout API is throwing 500s on every payment request (HIGH!), plus we noticed that the invoice PDF footer template has a hard-coded old copyright year (probably HIGH too if legal notices it!), and our retry helper duplicates backoff logic across two files and could be refactored into a cleaner utility function (also maybe medium/high for tech debt). Oh, and if a region goes down while Redis is full, queue jobs could potentially drop (DEFINITELY HIGH!!).

### After (Strict STE)

1. Checkout API failures
   - `Result:` The checkout API returns HTTP 500 on all payment requests.
   - `Severity:` high
   - `Cause:` Unknown (logs not yet inspected).
   - `Action:` Inspect the checkout API logs to find the cause.
2. Invoice PDF footer
   - `Result:` The invoice PDF footer shows the wrong copyright year.
   - `Severity:` medium
   - `Cause:` The footer template uses a hard-coded year.
   - `Action:` Replace the hard-coded year with the current year value.
3. Queue job loss risk (conditional)
   - `Result:` Queue jobs may drop if both preconditions occur: a region goes offline and Redis reaches full memory.
   - `Severity:` medium
   - `Action:` Add a Redis memory alert before capacity is full.
4. Retry helper cleanup
   - `Result:` The retry helper duplicates backoff logic across two files.
   - `Severity:` low
   - `Action:` Move the shared backoff logic into one helper function.

### Why it changed

- Reserves `high` strictly for active work stoppage, data loss, or security risk (item 1).
- Calibrates wrong output that does not stop work as `medium` (item 2).
- Applies the **risk-inflation guard** (`[STE-39]`) to item 3: does not label a conditional future risk `high`, and lists both required preconditions.
- Calibrates a maintainability improvement to correct code as `low` (item 4).
- Marks the unverified cause explicitly as `Unknown` rather than guessing.

---

## Example 4: `Question:` Clarification Block (Strict STE Scoped Only)

**Traces:** `[STE-30]`, `[STE-31]`, `[STE-32]`, `[STE-19]`, `[STE-29]`

### Before (questions buried in a declarative paragraph)

> I've reviewed the migration script and it mostly looks ready to go, though before I run it I was wondering whether you'd prefer to backfill the legacy records inline or via a separate worker job, and also if we need to keep the old `user_role_v1` column around for another release for reporting tools that might still query it. Let me know what you think!

### After (Strict STE)

The migration script needs two decisions before execution.

Question: Should the migration backfill legacy records inline or in a separate worker job?
Question: Must the schema keep the `user_role_v1` column for one more release?

### Why it changed

- Leads with the key status (`two decisions before execution`) and removes filler (`mostly looks ready`, `I was wondering`, `Let me know what you think!`).
- Places each question on its own line with the literal `Question:` prefix so a busy supervisor spots every blocker immediately.
- Note: **Scope this prefix strictly to Strict STE only** (for agent-to-user blockers). Do not inject `Question:` inside rewritten essays, customer emails, or Natural STE prose.

---

## Example 5: Code, Command, and Direct-Quote Exclusion

**Traces:** `[STE-03]`, `[STE-08]`, `[STE-27]`

### Before (wordy prose around protected artifacts)

> Sure, I'd be happy to help explain that failure! Basically, it looks like the test suite stopped because the parser couldn't accept the flag format in this command:
>
> ```bash
> python3 scripts/validate.py --strict-mode=yes --allow-legacy="don't warn"
> ```
>
> The exact message that was returned said "don't pass boolean strings; use --strict-mode instead", which means the flag doesn't take `=yes` anymore.

### After (Strict STE)

The test suite failed because `scripts/validate.py` rejected the flag value.

```bash
python3 scripts/validate.py --strict-mode=yes --allow-legacy="don't warn"
```

The command returned this error: "don't pass boolean strings; use --strict-mode instead". The `--strict-mode` flag no longer accepts `=yes`.

### Why it changed

- Removes filler (`Sure, I'd be happy to help`, `Basically, it looks like`) and replaces contractions in surrounding prose (`couldn't` -> `rejected`, `doesn't ... anymore` -> `no longer`).
- Leaves the fenced `bash` command, `--allow-legacy="don't warn"`, inline flag tokens, and the direct quote `"don't pass boolean strings; use --strict-mode instead"` character-for-character untouched, including the contraction `don't` inside both.
