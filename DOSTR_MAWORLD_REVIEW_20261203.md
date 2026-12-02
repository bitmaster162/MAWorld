# DOSTR-1 / MAWorld - review material for Claude (2026-12-03)

Status: PASS_WITH_CONDITIONS for scoped offline checks; SECURITY_TRIAGE_HOLD;
full VERIFY, owner adjudication, hosted CI for this local branch and production HOLD.
No migration or external effect authority. This is a recommendation, not an
accepted owner decision.

## Exact source and coverage

- Public bitmaster162/MAWorld, main baseline 264e6ced95273fcd2a7112c628bedf9ffd4035a8.
- Clean isolated clone; 498 tracked paths; 9 reachable commits in the clone.
- Current and historical environment-file names: .env.example only.
- Gitleaks 8.30.1, existing installed scanner (binary SHA256
  17157e2ee8b76fc8b1d8bee607a250e34b8a8023c8bc81822d4b5ee4d78fcb7c).
  Redacted scans of --all reachable history and current directory each produced
  four findings (exit 23): one private-key in kf-store-pg/tests/dedup.rs and
  two stripe-access-token plus one generic-api-key in tests/test_secrets_dlp.py.
  The files are tests, not proof of credential validity or non-validity. Treat
  all four as triage HOLD. No values copied here, no remote validation, no
  rotation or history rewrite. No claim of zero leaks; unreachable refs,
  external stores and unknown scanner coverage excluded.
- No open issues or PRs returned by GitHub search at observation.
- Exact baseline push workflow runs 33017810348 (adversarial) and 33017810337
  (Rust) both success; job steps read back. These are existing CI evidence,
  not fresh CI on the local documentation branch.
- Local static supply-chain verifier PASS (3 lock profiles / 71 entries,
  3 pinned images, 169 Rust packages and ordered migrations).
- Local selected Python suite 7/7, 81 assertions PASS with minimal environment.
  Synthetic in-memory proposal -> challenge HOLD -> policy DENY -> eval
  HOLD_NO_BASELINE also PASS (7 assertions); no executor invoked.
- Full VERIFY.ps1 NOT RUN: OSV makes network requests; Rust script uses Docker
  with --rm, and active suites include DB/venue/payment boundaries. No service
  launch, install, credentials, trading, Stripe, production or deletion.
  July STATUS results below remain historical; no promotion implied.

## Overlap and disposition proposal (Claude adjudicates)

| MAWorld source | Existing owner / overlap | Recommended transfer or boundary |
|---|---|---|
| libs/maworld_core/memory_provenance.py, bitemporal_memory.py, canon_sod.py; memory-governor / workflow-runtime contracts | continuityos: local memory, canon, frontiers, checkpoints, handoff, bi-temporal recall; owner Twin/JARVIS/Memory | Keep continuityos canonical. Compare source-bound candidate verification, signed approval/policy/nonce replay and negative tests against exact owner HEAD. Port only missing invariants as tests/adapters via owner, never overwrite active PRs. |
| action_authority.py, capability.py, policy_engine.py, hardened_effect_registry.py, canon_sod.py | continuityos governance/execution plus agent-authority seven-gate precheck | Do not turn the public precheck into an executor. Export inert gate-answer/evidence fixture mappings for agent-authority; evaluate actual hash-bound action/approval and idempotency invariants with the continuityos owner. Explicitly distinguish a precheck from authorization. |
| evidence_engine.py, compound_attestation.py, provenance/knowledge schemas, CAS and intake | archiveos core ingest, evidence, proof packs, manifests and raw/derived boundary | Transfer tests/contracts for source binding, verified claims and restore proof only after comparison; no second canonical archive or automatic promotion. |
| apps/knowledge-foundry/kf-intake, kf-parser, kf-store-pg, schema/001-004 | Partially overlaps ArchiveOS ingestion; Rust authority v3 and tenant-isolation boundary are distinct implementation | Preserve as isolated R&D candidate; prove non-interference, trusted build/clock and migration/crash/restore lifecycle before deciding separate deployment. No DB/container launch or production decision. |
| eval_registry.py, trace_bridge.py, global_cycle.py, agents_runner.py | Existing evaluation, coordination and JARVIS/continuity tracks | Reuse portable golden-set regression/claim binding test cases where missing. The runner hardcodes venue.order and Challenger ACT merely means no refutation, not approval; do not transplant into generic routing without typed actions and external gate. |
| money-forge, trading-cell, secrets-broker, live transport, external attestation | Commercial/trading/authority owners | HOLD. No Stripe, key custody, real orders, or production work. |

Recommendation: keep MAWorld as a research/reference monorepo while extracting
small, reviewed contracts and tests into the existing owners; do not create
another operational control plane. No files transferred. Compare against current
target implementations before accepting any port. This comparison is bounded
to MAWorld source interfaces and freshly read target README descriptions, not
a line-by-line semantic equivalence proof. Target README blob identifiers:
continuityos 6e2536c956bfd8ff81928543ffb99b4249078075;
agent-authority 76f8e65c302f6b66bd1071207a7d38cd3772991d;
archiveos 95183f4d3eb8739eeffb4ec812fc2716c1ff95b9.
MAWORLD_INFO_CODEX.md was not located in checked local evidence directories,
Library title search or Drive search. It must be supplied/linked by Claude
before final disposition if material. No claim that it does not exist.

## Owner review gates

P0: classify the 4 scanner findings; if any real/ever-used credential is
confirmed, Robert controls revocation and disclosure decisions. Do not
exercise credentials or mutate the public repository in this review.
P1: Claude decides module ownership and reviews exact candidate commit;
recipient owners compare contracts and accept individual transfers.
P2: full isolated VERIFY and new CI only with explicit applicable owner gates.
No public branch/PR or issue created under no-publication constraint.
LIVE OFF / BUILD_FREEZE BLOCKED / production HOLD.
