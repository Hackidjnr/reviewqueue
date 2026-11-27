# ReviewQueue

**Shared proposals. Reasoned decisions. A public record.**

A community proposal-review prototype for Gnome Tavern. Not affiliated with Gno.land. Unaudited; no funds, token voting, legal arbitration, or verified identities.

## Status — read this first

- Genuine Gno realm implemented, formatted and linted with Gno v1.8.0 / language 0.9.
- **22 Gno unit tests passed**, including access controls and revision isolation. See `docs/realm-tests.txt`.
- Realm loaded and `Render` successfully queried on a **local gnodev chain**, not the public testnet.
- Responsive browser sandbox implemented; **13 automated browser checks passed**. See `docs/browser-results.json`.
- Working light/dark mode with a sun/moon header toggle, persistent preference, system-default detection, cross-tab sync, keyboard support and graceful behavior when storage is blocked. All surfaces, dialogs, fields and status badges are themed. Mobile proposals use stacked cards rather than clipped desktop columns.
- **22 additional theme checks passed**, including 360px/390px layouts and both theme preferences. See `docs/theme-results.json`. Reproduce with `node docs/theme-check.mjs` after installing Playwright.
- The polished `web/index.html` uses fictional data and localStorage. It **does not connect a wallet or send blockchain transactions**. Its role selector is a simulation, not authentication. Every page labels it DEMO SANDBOX.
- The website's realm-status dialog queries the separate real local Gno realm through the read-only Node server.
- **Public Onyx upload committed successfully**, block **1445836**, hash `faa66c0156973986d5770506009ba166b3d0b24f4f88f48acab13b0c882763df`. Transaction source exactly matches `deployments/onyx/realm/`. Fee paid: **0.012275 testnet GNOT**, using free faucet tokens. No purchased funds.
- **Activation is still pending at the latest verification.** Chain metadata reports `status: inert`, `pending: true`, with reason `waiting for a package approver to enable it`. The package-check service reports `passed`, but active `Render` is not yet available. Successful upload is NOT a working public application. See `docs/onyx/verification.json` and `package-meta-latest.json`.
- Adena connection, sign-only flow, signed Onyx simulation and user-authorized broadcast worked through the separate utility in `tools/onyx-deploy/`. This does **not** make the polished sandbox wallet-connected.
- **Activation verification, real application writes, connected-wallet frontend, independent user testing, final demo video, and hackathon submission remain pending.** No claims of traction or audit.

## Problem and intended users

Small builder communities review workshop ideas, shared resources, and community initiatives in chats. Decisions become hard to trace; requests for changes lose context. ReviewQueue gives each proposal an explicit state, two assigned reviewers, written reasons, and retained round history.

Initial target: a community coordinator with two independent reviewers and one proposer. This target is an assumption until validated with consenting users.

## Decision workflow

1. A coordinator creates a workspace and becomes its chair.
2. An address submits a proposal with title, category, and public summary.
3. The chair assigns two distinct valid addresses; neither may be the author. Reviewers cannot change mid-round.
4. Each reviewer publishes one verdict (`approve`, `changes`, `reject`) and a nonempty reason.
5. Only the chair finalizes, and only after two reviews. Two approvals => approved; two rejections => rejected; every other combination => changes requested. The chair cannot choose a different result.
6. Only the author can revise a changes-requested proposal. This opens a new round, clears assignments, retains prior summaries/reviews/history, and requires new assignment and fresh reviews. Old reviews cannot decide a new round.
7. The author can withdraw only before assignment or while changes are requested. Terminal decisions cannot be reopened in this MVP.

## Architecture

```
Browser sandbox (localStorage, fictional identities)
    └── GET /api/realm → Node HTTP server → local Gno RPC qrender

Native Gno path (separate from sandbox)
    gnoweb Actions / gnokey → Gno realm → persisted workspaces,
    proposals, assigned reviewers, round history and decision rules
```

**Why Gno:** shared mutable realm state and crossing-function caller authorization enforce the workflow. Native `Render` gives an independently inspectable view without depending on the custom frontend. A centralized database could also implement this workflow; the trade-off here is public, independently queryable state in exchange for privacy, storage and network constraints. Gno is not merely a receipt added after offchain decisions.

### Realm API

Local development module: `gno.land/r/reviewqueue_demo/reviewqueue` (`realm/`).

Uploaded Onyx module: `gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue` (`deployments/onyx/realm/`). Do not repeat AddPackage: this path is already uploaded and awaiting activation.

- [Package-check status](https://gpas.onyx.testnets.gno.land/?path=gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue)
- [Expected native realm URL (may not render until activation)](https://latest.testnets.gno.land/r/g1plzh3j25w8l7mrc4htm9xn0vekqqpxf5k9k8aa/reviewqueue)
- [Public transaction receipt](https://rpc.onyx.testnets.gno.land/tx?hash=0xfaa66c0156973986d5770506009ba166b3d0b24f4f88f48acab13b0c882763df&prove=false)

- `CreateWorkspace(name, purpose)`
- `Submit(workspaceID, title, summary, category)`
- `AssignReviewers(id, first, second)`
- `SubmitReview(id, verdict, reason)`
- `Finalize(id)`
- `Revise(id, summary)`
- `Withdraw(id)`
- `Snapshot()` — lightweight read-only JSON summary, not a complete history export
- `Render(path)` — native Markdown with individual proposal/history pages

Crossing functions accept a `realm` first argument in Gno. From a wallet/gnokey call this is supplied by the runtime. Authorization uses `cur.Previous().Address()`, never an actor parameter supplied by the caller.

## Run the website

Node 20+; no runtime npm dependencies:

```sh
node server.mjs
```

Open http://localhost:3000. Without a local chain the sandbox remains functional and the status dialog reports the chain unavailable.

Or open `web/index.html` directly for the standalone sandbox. Persistence depends on browser localStorage permissions; the file viewer may restrict storage or network access. Download and open in a browser if needed.

## Run Gno tests and local chain

Install Gno using official instructions: https://docs.gno.land/builders/install

This build used **release v1.8.0**; do not silently upgrade between local tests and testnet deployment. The matching Gno source tree must be available as GNOROOT when using release binaries whose compiled root points to a CI directory. Example:

```sh
# Install official binaries for the tested version.
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh -o install-gno.sh
# Inspect before executing.
sh install-gno.sh --version v1.8.0

# Obtain matching stdlib/examples for GNOROOT if not bundled in your installation.
git clone --depth 1 --branch v1.8.0 https://github.com/gnolang/gno.git ../gno-toolchain
export GNOROOT="$(cd ../gno-toolchain && pwd)"
export PATH="$HOME/.gno/bin:$PATH"

cd realm
gno fmt .
gno lint .
gno test -v .
gnodev local -root "$GNOROOT" -unsafe-api=false .
```

Run Node in a second terminal. Native realm page: http://localhost:8888/r/reviewqueue_demo/reviewqueue . The native Actions tab supports real local-chain calls with separately funded local development keys; test-only mock callers are used by the unit tests, not by production functions. A public Onyx AddPackage transaction has separately been committed; activation and application calls remain unverified.

For a live preview on a remote workspace, bind `-web-listener 0.0.0.0:8888`. The Node server always binds 0.0.0.0 and calls Gno RPC internally, so frontend code never uses a browser-facing localhost backend address.

### Browser checks

With Node server and local Gno chain running:

```sh
npm install --no-save playwright
npx playwright install --with-deps chromium
node docs/browser-check.mjs
```

Checks include approval flow, revisions, history preservation, new-round isolation, safe text rendering, storage reload, empty search, local-realm response, mobile overflow, and runtime errors. Tooling dependencies are not necessary for ordinary website use.

## Safety and limits

- **All realm content is public and may be permanently replicated.** Do not put personal data, applications containing secrets, documents, or sensitive grievances onchain.
- Wallet addresses are not verified humans. A chair can select biased reviewers, create Sybil identities, or collude. Two addresses do not guarantee independence or fairness.
- A chair can stall assignment/finalization. There is no deadline, appeal, chair transfer, or liveness guarantee in this MVP.
- Creator authorization and reviewer validity are enforced; no payments are accepted or managed by application code. Do not send funds to this realm.
- User-generated Markdown is escaped. No arbitrary HTML or offsite user links are rendered.
- Text limits and overall caps (1,000 workspaces, 10,000 proposals) limit some abuse, but public submission remains spam-prone. These are prototype limits, not a production scaling design. History and render output can grow; pagination, per-workspace indexing and rate limits are pending.
- Local tests are not an independent security audit. gnodev can reset and local state is ephemeral.
- Native chain access does not depend on trusting the demo identity switcher.

## Next milestones (not completed)

1. Verify Onyx activation without resubmitting the upload. If still inert despite a passed package check, ask the network maintainers to inspect the pending activation.
2. Execute and verify the first real workspace/proposal calls once active. Upload evidence is already recorded; application mutation evidence is still pending.
3. Add a distinct connected-wallet mode. Read real proposals, build native Gno calls, show signing previews, and distinguish demo from chain data visibly.
4. Exercise create → assign → two reviews → finalize and revision → fresh reviews with separate consenting testers. Do not present self-controlled addresses as independent user traction.
5. Validate the workflow with one actual community; collect usability feedback, improve spam/liveness controls, and build a concise demo and submission package.

## Verify the uploaded module locally

The address-specific package was tested with the same 22 tests. From the repository root, with Gno v1.8.0 and GNOROOT configured:

```sh
cd deployments/onyx/realm
gno test -v .
```

The deployed upload contains only `gnomod.toml` and `reviewqueue.gno`. The test file was added to this repository for reproducibility and is not part of the uploaded transaction.

### Deployment utility caution

`tools/onyx-deploy/` is a separate static utility, not the finished app. It can request a real signature and broadcast an AddPackage transaction after an exact-source check, successful simulation, separate acknowledgement and final confirmation. **Do not use it to upload the existing path again.** Guards enforce the expected wallet, Onyx, exact source, no attached send amount, max storage deposit 20 testnet GNOT and fee at most 0.1 testnet GNOT. Source integrity pinning must be updated intentionally if packaging changes. It is unaudited; there is no generic mainnet deploy feature. Private keys remain in Adena.

## License and attribution

MIT, see LICENSE. Gno toolchain and its built-in libraries are third-party dependencies from https://github.com/gnolang/gno (consult their licenses). Tests import `gno.land/p/nt/testutils/v0` from that repository (preserve its source license if vendored). Playwright is a testing dependency (Apache-2.0). No third-party images, fonts, paid APIs, or external CDNs are used in the website.

AI coding assistance was used for this prototype. It is not an audit. Project direction selected by the user: community proposal review. Sample names, proposals and activity are fictional.
