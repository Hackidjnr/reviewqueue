ReviewQueue — Onyx deployment v4

THIS VERSION CAN BROADCAST. V3 could only simulate.
Extract this ZIP, upload the ReviewQueue-Deploy folder at https://app.netlify.com/drop, and open the resulting HTTPS site in the same browser as Adena. The folder root must contain index.html, app.js, proto.mjs and package.json. This is a deployment utility, not the public ReviewQueue application frontend.

FLOW
1. Connect and check Onyx.
2. Read/tick the acknowledgement. Open Adena sign-only review. Check chain onyx-1, your creator address, your address-owned /reviewqueue package path, one AddPackage, max_deposit 20000000ugnot, empty attached send, and fee at most 0.1 testnet GNOT. Reject anything unexpected. Approve only if these match. Signature is a real transaction authorization but signing alone does not broadcast.
3. Run signed dry run. It must pass. The page retains the inspected signature in tab memory only.
4. Read the separate broadcast authorization and tick it only if you want to deploy. Click Broadcast deployment and read/accept the final confirmation. This sends the exact inspected and simulated signed bytes ONCE to Onyx. THERE IS NO SECOND WALLET POPUP. The page repeats simulation immediately before broadcasting.
5. Send the transaction hash/result screenshot. If a timeout/error occurs after broadcast was attempted, DO NOT repeat deployment. Click Check last transaction receipt. Unknown outcome is not failure. Only the public transaction hash is saved locally, never the signed bytes.

COST LIMITS
Only free Onyx testnet tokens. Up to 20 testnet GNOT storage deposit plus the inspected fee (at most 0.1 testnet GNOT); the cap is not an estimate of the actual charge. A transaction or package failure can still consume fees. No mainnet, no purchased funds, no wallet recovery words/private keys requested. Source and realm state are public.

STATUS AND LIMITATIONS
The user's v3 Onyx simulation passed: GasWanted 12274607, GasUsed 11158764; msg:0 success:true. No broadcast occurred in v3. Independent account query after that showed 100000000ugnot and sequence 0. Address-specific source passed 22 local Gno tests. V4 transaction guard/decoder synthetic checks and mocked browser deployment flow passed; no live v4 broadcast has been performed by the assistant.

AddPackage inclusion is NOT proof of realm activation. Onyx may enable uploaded packages asynchronously. After inclusion, independently verify the chain transaction, source package status, and active Render before claiming a working public deployment. This is an unaudited prototype. Retest simulation if any source changes.

SAFETY
Do not share signed transaction bytes. A valid signature can be broadcast by anyone holding it. The utility only sends signed bytes to the official Onyx RPC for simulation and, after explicit authorization, broadcast. No external scripts/analytics, no signing fallback, no private keys on the server. Do not reload between signing and simulation/broadcast. The tab refuses another upload after its first broadcast attempt; a saved hash also locks repeat signing after reload. A browser storage failure may weaken cross-reload repeat protection, so always check the public receipt before retrying anything.
