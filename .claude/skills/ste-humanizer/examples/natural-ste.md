# Natural STE Examples (Default Mode)

> **Illustrative notice (`[STE-42]`):** Every example below is illustrative, written to show how Natural STE keeps technical writing clear and scannable without sounding robotic. None are recorded production logs or benchmark outputs.

Natural STE keeps STE's core clarity (key point first, active verbs, plain words, short paragraphs, warnings before risky steps, and canonical technical terms) while relaxing rigid 20/25-word caps, contraction bans, strict synonym bans on non-technical words, and forced supervisor templates. See `references/asd-ste100.md` for full rules.

---

## Example 1: Technical Explanation

**Demonstrates:** Relaxed 25-word ceiling, natural contraction, consistent technical terms (`access token`, `refresh token`), key point first.

### Before (dense and buried lead)

> When examining how authentication sessions behave in our API gateway, it is important to note that due to the fact that access tokens are intentionally configured with a relatively short lifetime for security reasons, clients will periodically experience 401 Unauthorized responses, at which point they are expected to seamlessly utilize their stored refresh token to obtain a new access token without prompting the user to re-authenticate.

### After (Natural STE)

Clients periodically get `401 Unauthorized` responses because access tokens expire quickly by design. When an access token expires, the client uses its stored refresh token to request a new one, so users don't have to sign in again.

### Why it changed

- Puts the cause and behavior in the first sentence instead of hiding behind `When examining... it is important to note that`.
- Keeps the exact technical terms (`access token`, `refresh token`, `401 Unauthorized`).
- Uses a natural 25-word second sentence rather than chopping it into stiff 12-word fragments, and keeps `don't` for readable flow.

---

## Example 2: Status Update

**Demonstrates:** Lead with outcome, readable paragraphs, contractions kept, **no** forced `Result:`/`Severity:`/`Action:` template.

### Before (polite padding and vague recap)

> Hi team, just wanted to drop a quick update to let everyone know where we're at with the search indexing rollout! So far, we've been making really great progress and things are looking mostly positive. We finished migrating 3 of the 5 regional clusters yesterday, and everything has been running smoothly on those. The remaining 2 clusters haven't been started yet because we're still waiting on the DBA team to bump the replica memory limits, which we expect to wrap up by Thursday. Overall, things are moving in the right direction and I'll keep you posted!

### After (Natural STE)

We migrated 3 of the 5 regional search clusters yesterday, and they're running cleanly.

The remaining 2 clusters haven't started yet while we wait on the DBA team to raise the replica memory limits. We expect that work to finish by Thursday, after which we'll run the final two migrations.

### Why it changed

- Cuts chatbot/corporate padding (`just wanted to drop a quick update`, `making really great progress`, `Overall, things are moving in the right direction`).
- Keeps natural contractions (`they're`, `we'll`) and plain facts (`3 of the 5`, `yesterday`, `Thursday`).
- Skips the Strict STE `Severity:`/`Action:` template because this is a normal team update, not a defect report.

---

## Example 3: Planning Note

**Demonstrates:** Honest uncertainty and tradeoffs preserved, structured bullets, no staged opener, no forced `Question:` prefix in prose.

### Before (hedged fluff and buried decision)

> As we look ahead to the upcoming Q1 storage migration, it's worth taking a step back to recognize that there are several compelling options on the table, each with its own unique set of trade-offs. On the one hand, dual-writing to both databases gives us a really easy rollback path, though it could potentially introduce some latency overhead and definitely adds complexity to the application layer. On the other hand, doing a scheduled maintenance cutover keeps the code much simpler, although obviously there's going to be a window of downtime involved, which may or may not be acceptable to enterprise accounts depending on their SLAs. We'll probably need to align on which risk we're more comfortable taking before kicking off implementation.

### After (Natural STE)

We have two options for the Q1 storage migration:

- **Dual-write:** Gives us a fast rollback path, but adds application complexity and may increase write latency.
- **Maintenance cutover:** Keeps the application code simpler, but requires a downtime window that may conflict with enterprise SLAs.

Before we start implementation, we need to agree on whether we prefer lower downtime risk or simpler migration code.

### Why it changed

- Replaces throat-clearing (`take a step back to recognize`, `compelling options on the table`) with a direct two-option comparison.
- Preserves real uncertainty (`may increase`, `may conflict`) without stacking hedges (`could potentially`).
- Leaves the decision statement in natural prose instead of forcing `Question:` inside a planning document.

---

## Example 4: Conversational Debugging Reply

**Demonstrates:** Stripping chatbot residue, keeping exact commands untouched, ending with a clear non-buried question without robotic `Question:` formatting.

### Before (sycophancy, recap, and buried question)

> Great question! I totally see why that Docker build is confusing. Basically, the reason it keeps re-running `npm ci` every single time is because `COPY . .` is placed right before `COPY package*.json ./`, which invalidates the layer cache whenever any file changes! If you swap those two lines so `package*.json` is copied first, Docker will cache the install step properly. Let me know if you'd like me to go ahead and edit the Dockerfile for you, or if you're testing something else in that layer first, either way, happy to help! Hope that clears things up!

### After (Natural STE)

The Docker build re-runs `npm ci` on every change because `COPY . .` runs before `COPY package*.json ./`, which breaks the layer cache whenever any file changes.

Move `COPY package*.json ./` and `RUN npm ci` before `COPY . .`, and Docker will cache the install step.

Should I update the `Dockerfile` now, or are you testing another change in that layer?

### Why it changed

- Removes AI fluff (`Great question!`, `I totally see why`, `happy to help!`, `Hope that clears things up!`).
- Preserves `npm ci`, `COPY . .`, `COPY package*.json ./`, and `Dockerfile` verbatim.
- Puts the next-step question on its own final line so the reader cannot miss it, while staying conversational without a rigid `Question:` prefix.

---

## Example 5: Passive Voice Kept When Actor Is Unknown

**Demonstrates:** Active-voice preference yields to honesty when the actor is genuinely unknown (`[STE-17]`, L1-L3).

### Before (hedged and wordy)

> In looking through the audit logs from last night, it appears that the webhook signing secret may have been rotated at some point between 02:10 and 02:25 UTC, although there's currently no entry showing which account or automated job triggered it. As a result, incoming callbacks have been getting rejected by the API ever since that window.

### After (Natural STE)

The webhook signing secret may have been rotated between 02:10 and 02:25 UTC, though the audit logs don't show which account or job made the change. The API has rejected incoming callbacks since then.

### Why it changed

- **Does not fabricate an actor** just to force active voice (`Someone rotated...` or `The admin service rotated...` would invent an unverified claim).
- Keeps `may have been rotated` both passive and honestly uncertain while cutting unnecessary preamble (`In looking through the audit logs from last night, it appears that`).
- Tightens the second sentence into direct active voice (`The API has rejected incoming callbacks`) once the subject is known.
