# ReviewQueue

**Shared proposals. Reasoned decisions. A public record.**

A community proposal-review prototype for Gnome Tavern. Independent and unaudited; not affiliated with Gno.land. No token voting, payment handling, verified identities, or binding legal decisions.

## Current status — what is actually working

**Live website:** https://legendary-mandazi-34780c.netlify.app (Onyx testnet only).

- **Real Gno realm deployed and active on Onyx (`onyx-1`).** Native Render and package metadata have been independently queried successfully.
- **One complete public-chain approval workflow verified:** create workspace → submit proposal → assign two non-author reviewer addresses → two written approvals → chair finalizes → `approved`, with five proposal-history events.
- **All three accounts belong to the same user. This is functional testing, not independent adoption or three independent users.** The proposal and reviews disclose this on-chain.
- **New live frontend in `live/`:** reads actual workspace/proposal/review/history data from Onyx; includes Adena connection, account-aware controls for all seven mutating realm functions, exact-call inspection, sign-only → simulation → separate final broadcast confirmation, transaction receipts, and working light/dark themes.
- **Real-wallet custom frontend validation completed:** proposal #2 went through Submit → AssignReviewers → two written changes recommendations → Finalize to changes requested → author Revise → fresh assignments → two written approvals → Finalize to **approved, Round 2**. The public chain retains all four reviews across both rounds and all **10 history entries**. These user-operated writes used the hosted frontend with Adena. Evidence: `docs/onyx/proposal-2-finalized.json` and `.md`. Automated signing/broadcast browser tests still use mocks, not real keys.
- **Tests:** 22 native Gno tests, 41 new live-client unit checks, 25 new live-client browser checks. Historical sandbox checks: 13 workflow + 22 theme checks. These are not independent audits.
- **Public repository:** https://github.com/Hackidjnr/reviewqueue . This README describes the latest local deliverable; a manual repository upload is needed to publish updates if the repository is still on its first commit.
- Independent usability testing, final video and hackathon submission remain pending. Hosting and real-wallet acceptance of the main approval/revision workflow are complete; CreateWorkspace and Withdraw have not been real-wallet validated through the custom UI. No prize or security guarantees.

### Public chain links

- **Realm:** `gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue`
- [Native realm](https://onyx.testnets.gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue)
- [Approved test proposal #1](https://onyx.testnets.gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue:proposal/1)
- [Package-check service](https://gpas.onyx.testnets.gno.land/?path=gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue)
- Upload block **1445836**, hash `faa66c0156973986d5770506009ba166b3d0b24f4f88f48acab13b0c882763df`.
- Upload fee **0.012275 testnet GNOT**; later activation/application changes also lock storage deposits and consume fees. All funding came from free Onyx testnet tokens, with no purchased funds.
- Evidence: `docs/onyx/verification.json`, `package-meta-latest.json`, `first-proposal-finalized.json` and `.md`. Older files showing `inert` or empty state are historical snapshots, not current status.

**Do not redeploy the existing package path. It is already live.**

## Problem and workflow

Small communities review workshop ideas and shared initiatives in chats, where decisions and requests for changes lose context. ReviewQueue gives proposals explicit states, two assigned reviewer addresses, written reasons, and retained round history.

1. Anyone creates a workspace and becomes its chair.
2. An address submits a public proposal.
3. The chair assigns two distinct valid non-author reviewer addresses. Assignments remain fixed during the round.
4. Each reviewer submits one written `approve`, `changes`, or `reject` recommendation per round.
5. The chair finalizes only after two reviews. Two approvals approve; two rejections reject; every other pair requests changes. The chair cannot override the rule.
6. Only the author can revise a changes-requested proposal. Revisions open a new round, clear assignments, and preserve previous reviews and history.
7. The author can withdraw only while submitted or changes-requested. Final decisions cannot be reopened in this MVP.

Initial intended user: a coordinator, two reviewers, and a proposer in a builder community. This target remains an assumption until validated with consenting external users.

## Run the new live frontend

Node 20+; no npm runtime dependencies:

```sh
node live-server.mjs
```

Open http://localhost:3200. The static server binds `0.0.0.0`; the browser reads only the fixed public Onyx HTTPS RPC. It never calls a second sandbox service through browser-facing localhost URLs. Reading requires internet access but no wallet. For Adena, use a normal browser tab with the extension installed; restricted embedded previews may not expose wallet extensions or network access.

### Host it for free

Deploy the **contents of `live/`** as a static website (for example, manual Netlify Drop). `index.html`, `app.mjs`, `chain.mjs`, `proto.mjs`, `read-expression.mjs`, `styles.css` and `demo.html` must be at the site's top level. Do not upload the whole repository as the static site's root, or open the HTML from inside a ZIP.

The downloaded website bundle is arranged as a `ReviewQueue-Live/` folder ready to drag onto a static host. The user must perform hosting unless a deployment integration is explicitly connected. The hosted custom app is now available at https://legendary-mandazi-34780c.netlify.app .

### Live transaction flow

1. **Connect Adena:** checks the selected wallet's network is `onyx-1`. Mainnet/wrong-network writes are blocked. No private key, recovery words, or key export is requested.
2. **Fill an action:** controls are derived from the connected address and fresh chain state, not a simulated identity selector. Address checksum, text byte limits, and basic argument validation run locally; the realm remains authoritative.
3. **Inspect and sign:** choose a storage cap (0.5, 1 or 2 testnet GNOT). Adena signs one `/vm.m_call`, without broadcasting. The returned bytes are decoded and checked against the exact caller, realm, function, arguments, empty send amount, deposit cap and memo. Network fee must be at most 0.1 testnet GNOT. Only ordinary single-account signatures are currently supported.
4. **Simulate:** send the same signed bytes only to official Onyx `.app/simulate`. The signature is valid transaction authorization: never share encoded signed bytes. A simulation is not a deployment or a security audit.
5. **Explicitly broadcast:** only after simulation passes, tick the separate authorization and accept the final browser confirmation. **No second wallet popup appears.** The app rechecks the wallet/network, account sequence and permissions, repeats simulation, then submits the exact bytes once.
6. **Verify receipt/state:** only a committed, successful chain response is reported as success. On broadcast timeout/transport error, the result is unknown and its public hash is retained for receipt checking. The app blocks new actions for that address while the last saved receipt is unresolved. No automatic retry or optimistic proposal mutation.

Signed bytes stay only in tab memory; closing/reloading the page discards them. Only theme preference and public receipt metadata are saved by the live app. Local UI disconnect does not revoke Adena's site permission; revoke access separately in the wallet if desired.

## Separate sandbox mode

`live/demo.html` and the original `web/index.html` are explicitly labelled fictional browser sandboxes. Their role selector is not authentication. Demo state uses localStorage and never sends chain transactions. The live app links to the demo as a separate page; it never silently substitutes demo records on RPC failure.

The original local-development server remains available:

```sh
node server.mjs
```

That serves the sandbox at http://localhost:3000 and its historical read-only local-chain status endpoint. It is not the new live frontend. A sandbox hosted without that endpoint shows the local-status check unavailable.

## Architecture

```text
live/index.html + app.mjs (static frontend, persistent light/dark preference)
  ├─ fixed Onyx HTTPS RPC → read-only realm queries → real proposal/history UI
  ├─ Adena SignTx → exact signed-call inspector → official simulation query
  └─ explicit final confirmation → broadcast_tx_commit → receipt + fresh read

Separate demo.html / web/index.html → fictional localStorage workflow only

Gno realm → persisted workspaces, assignments, reviews, rounds and decision rules
```

**Why Gno:** shared realm state and crossing-function caller authorization enforce the workflow. Native Render provides a separately inspectable public view. A centralized database could implement a similar process; here the trade-off is independently queryable public state at the cost of privacy, storage fees and network constraints. It is not merely a blockchain receipt for off-chain decisions.

### Read projection and view bounds

The deployed `Snapshot()` exports only a small summary, not authors/reviewers/full history. To avoid redeploying an active realm, the new frontend uses a fixed, bounded **read-only `vm/qeval_json` expression** in `live/read-expression.mjs`, reading the existing public realm variables and returning a JSON string. It does not call mutating functions or send a transaction. This projection is coupled to this exact realm schema and must be retested if code/network formats change.

The live view loads at most **100 workspaces**, the **latest 20 proposals**, and the **latest 50 reviews and history entries per loaded proposal**. Counts clearly distinguish loaded records from chain totals; exports are labelled limited views. An outage marks prior data stale and disables writes. There is no full-data pagination or archive export yet. A query that exceeds node execution/output limits fails visibly rather than producing fake records.

### Realm API

- `CreateWorkspace(name, purpose)`
- `Submit(workspaceID, title, summary, category)`
- `AssignReviewers(id, first, second)`
- `SubmitReview(id, verdict, reason)`
- `Finalize(id)`
- `Revise(id, summary)`
- `Withdraw(id)`
- `Snapshot()` — lightweight JSON summary
- `Render(path)` — Markdown with proposal-history views

Crossing functions have a leading `realm` argument supplied by the runtime in wallet calls. Authorization uses `cur.Previous().Address()`, never an actor parameter passed by the frontend.

## Reproduce tests

### Native Gno

Tested with **Gno v1.8.0 / language 0.9**. Install official tools: https://docs.gno.land/builders/install . With the matching source/stdlib tree as `GNOROOT` if needed:

```sh
export GNOROOT=/path/to/matching/gno-source
cd deployments/onyx/realm
gno fmt .
gno lint .
gno test -v .
```

`deployments/onyx/realm/` is the exact address-specific source, plus tests added for reproducibility. The upload contained only `reviewqueue.gno` and `gnomod.toml`. `realm/` retains the original local development module `gno.land/r/reviewqueue_demo/reviewqueue`. To inspect that local chain:

```sh
cd realm
gnodev local -root "$GNOROOT" -unsafe-api=false .
```

### Live client

```sh
node docs/live-unit-tests.mjs
npm install --no-save playwright
npx playwright install --with-deps chromium
# Start node live-server.mjs in a separate terminal first.
node docs/live-browser-check.mjs
```

Optional `REVIEWQUEUE_LIVE_URL` changes the tested frontend URL. Optional `PLAYWRIGHT_MODULE` points to an installed Playwright ESM module.

- **41 unit checks:** exact signed-call guard, altered caller/realm/function/args/cap/send/fee/memo/multiple-message rejection, Bech32 checksums, all action argument validation, UTF-8 bounds and role/state permissions.
- **25 browser checks:** actual Onyx reads, approved proposal and history, separate demo/no impersonation, missing wallet, themes, mobile overflow, escaped user HTML, sign/simulate/authorize/broadcast gates, cancellation, account/network changes, failed simulation, commit refresh, correct base64 receipt hash, unknown outcomes and duplicate-action blocking. All signing/broadcasting in these tests is mocked and RPC-intercepted; only read checks contact real Onyx.
- Evidence: `docs/live-unit-test-output.txt`, `live-browser-results.json`, `live-light.png`, `live-dark.png`, `live-mobile.png`, `live-proposal.png`.
- Historical demo test scripts/evidence remain under `docs/`. They test the separate sandbox, not the live wallet flow.

## Safety and limitations

- **Unaudited prototype. Public data can be permanent.** Never include private documents, personal data, credentials or sensitive grievances. Frontend escaping does not make public posting private.
- Addresses are not verified humans. A chair may choose biased/Sybil reviewers or stall; no appeal, deadlines, chair transfer or guaranteed liveness exists.
- App code does not accept/manage payments. Network fees and storage deposits still apply to writes. Failed transactions may consume fees. Do not send funds to the realm; use only free Onyx tokens.
- Signed transactions can be broadcast by anyone holding them. The utility sends them only to official Onyx simulation/broadcast after the described consent flow; they are not logged or persisted by app code. RPC operators can see simulated signed bytes. Never share them.
- Chain state and account sequence can change between checks and inclusion. Final on-chain execution is authoritative. A timeout is an unknown outcome, not proof of failure. Browser storage can be cleared; receipt persistence is best-effort, so do not blindly retry after reload.
- Frontend permissions are convenience checks, not a security boundary. A fake frontend/compromised host can lie; inspect Adena and the native realm. No mainnet or cross-chain support.
- Text/global realm caps (1,000 workspaces, 10,000 proposals) do not solve spam, unbounded history or gas growth. The UI's bounded read projection is not a complete scaling solution.
- Account refresh is checked on focus and periodically while connected; wallet/network are rechecked before signing/simulation/broadcast. A known wallet-integration or schema mismatch fails closed; no arbitrary CLI/key-import fallback.
- The real public-chain approval test uses self-controlled accounts and does not validate community usefulness or prove independent testers.

## Remaining milestones

1. Completed: host the frontend and validate genuine Adena writes through it.
2. Completed: changes-requested → author revision → new assignments/reviews → approved Round 2, retaining all 10 history entries. All accounts are self-controlled; this is not independent adoption.
3. Gather consenting external usability feedback, improve liveness/spam handling and add pagination.
4. Publish the latest source/evidence, record the demo video and complete the hackathon submission before its deadline.

## License and attribution

MIT, see LICENSE. Gno toolchain/libraries and `gno.land/p/nt/testutils/v0` are third-party dependencies from https://github.com/gnolang/gno; consult their licenses. Playwright is a development-only dependency (Apache-2.0). The frontend has no third-party runtime scripts, fonts, images, CDNs or paid APIs.

AI coding assistance was used. It is not an audit. Project direction selected by the user: community proposal review. Demo identities are fictional. The live workshop test uses the user's own three accounts, as disclosed on-chain.
