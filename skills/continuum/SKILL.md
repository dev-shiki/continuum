---
name: continuum
description: Trade, inspect, and clear Walrasian functional liquidity batches on Continuum (`gno.land/r/nym-continuum418/continuum` and `gno.land/r/nym-continuum418/arena`) across native `ugnot` and pure `GRC20/GRC20` markets using gnomcp tools.
---

# Continuum (`gnomcp` Agent Skill)

## When to use

Use this skill when the user asks to:
- Inspect live Walrasian markets (`EMBR/ugnot` Market #1 and `EMBR/gnUSDC` Market #2), equilibrium prices (`p*`), quote asset metadata (`GetMarketQuoteInfo`), or `cur.Sub("v/<id>")` liquidity vaults on Continuum.
- Claim `EMBR` or `gnUSDC` test tokens from the Arena faucets (`Faucet`, `FaucetUSDC`), approve allowances (`Approve`, `ApproveUSDC`), or net LP desk credits (`NetLPDeskCredits`).
- Submit buy or sell limit intents (`SubmitBuyIntent` for native `ugnot` markets, `SubmitBuyIntentGRC20` for `GRC20/GRC20` markets, `SubmitSellIntent` for base sells), cancel intents (`CancelIntent`), reconcile direct transfers (`SyncVault`), or clear a batch (`ClearBatch`).
- Configure or inspect delegated session-key spend caps (`ConfigureSessionPolicy`, `GetSessionPolicySnapshot`).

## Guardrails

- Never invoke write tools (`gno_call`, `gno_run`) before checking `gno_auth_status` to confirm an active, authorized session. If no session is active, guide the user through `gno_session_propose` instead of guessing keys.
- Always query `gno_render` with `path: "agent"` (`gno.land/r/nym-continuum418/continuum` or `gno.land/r/nym-continuum418/arena`) rather than `""` or `"market/1"` when gathering machine context. Default human routes embed Base64 SVG charts, whereas `:agent` stays strictly under 1,800 bytes.
- Check market quote mode via `GetMarketQuoteInfo(marketID)` before submitting buys or vault deposits:
  - Native `ugnot` markets (`isGRC20Quote == false`, e.g. Market #1 `EMBR/ugnot`): use `SubmitBuyIntent` (with `send="<reqQuote>ugnot"`) and `DepositVaultQuote`.
  - Pure `GRC20/GRC20` markets (`isGRC20Quote == true`, e.g. Market #2 `EMBR/gnUSDC`): approve Continuum's hub address (`g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu`) on the quote token (`ApproveUSDC`), then call `SubmitBuyIntentGRC20` (non-payable); for vaults, approve the vault's `SubAddr` and call `DepositVaultQuoteGRC20`. Note that `Flash` is restricted to native `ugnot` markets.
- Respect Continuum anti-dust floors, priority eviction rules, and fixed-point scaling (`PriceScale = 1_000_000`, so `2.40` quote/base is `2400000`):
  - `SubmitBuyIntent` / `SubmitBuyIntentGRC20`: `reqQuote = ceil(amountBase * maxPrice / 1_000_000)` must be `>= 100` (`MinIntentQuote`).
  - `SubmitSellIntent`: `amountBase` must be `>= 10` (`MinIntentBase`), and the caller must first approve Continuum's hub address (`g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu`) on `EMBR` via `r/arena.Approve`.
  - Queue anti-griefing (`MaxPendingIntents = 64`): when full, Continuum automatically evicts the worst-priced resting order (or enforces `> 32` cross-side anti-starvation parity) and refunds 100% of its escrow; uncompetitive orders abort with `ErrIntentCapReached`.
- Never attempt to call `ConfigureSessionPolicy` or `RevokeSessionPolicy` from a delegated session key; Continuum blocks self-escalation (`ErrSessionSelfEscalation`) via `runtime.GetSessionInfo()`.
- Restrict autonomous writes to `onyx-1` or local `gnodev` unless the user explicitly confirms mainnet parameters.

## Flow

1. Read compact state (`gno_render` `:agent`):
   - Call `gno_render(realm="gno.land/r/nym-continuum418/continuum", path="agent")` to read active market IDs, pairs (`EMBR/ugnot`, `EMBR/gnUSDC`), last clearing price, preview `p*`, eviction count, and vault `SubAddr` balances.
   - Optionally call `gno_render(realm="gno.land/r/nym-continuum418/arena", path="agent")` for `grc20reg` keys (`gno.land/r/nym-continuum418/arena.EMBR` and `gno.land/r/nym-continuum418/arena.gnUSDC`), faucet stats, and LP desk netting state.

2. Evaluate exact quotes at zero gas (`gno_eval`):
   - Preview uniform clearing price and matchable volume:
     `gno_eval(path="gno.land/r/nym-continuum418/continuum", expr="PreviewEquilibrium(1)")`
     `gno_eval(path="gno.land/r/nym-continuum418/continuum", expr="GetMarketQuoteInfo(2)")`
   - Check vault or trader balances:
     `gno_eval(path="gno.land/r/nym-continuum418/continuum", expr="GetVaultSnapshot(1)")`
     `gno_eval(path="gno.land/r/nym-continuum418/arena", expr="BalanceOf(\"g1...\")")`
     `gno_eval(path="gno.land/r/nym-continuum418/arena", expr="BalanceOfUSDC(\"g1...\")")`

3. Verify authorization (`gno_auth_status`):
   - Call `gno_auth_status()` before any state-changing call.
   - Confirm an active, un-expired session or testnet agent key is configured for `gno.land/r/nym-continuum418/continuum` and `gno.land/r/nym-continuum418/arena`.

4. Execute state transitions (`gno_call`):
   - Claim `10,000 EMBR` and `10,000 gnUSDC` on testnet:
     `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/arena", func="Faucet", args=[])`
     `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/arena", func="FaucetUSDC", args=[])`
   - Trade on Market #1 (`EMBR/ugnot`, native quote):
     `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/continuum", func="SubmitBuyIntent", args=["1", "500", "2400000"], send="1200ugnot")`
   - Trade on Market #2 (`EMBR/gnUSDC`, pure `GRC20/GRC20`):
     1. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/arena", func="ApproveUSDC", args=["g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu", "1200"])`
     2. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/continuum", func="SubmitBuyIntentGRC20", args=["2", "500", "2400000"])`
   - Submit a sell intent on Market #1 or #2 (approve Continuum hub address `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu` on `EMBR` first, then submit):
     1. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/arena", func="Approve", args=["g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu", "500"])`
     2. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/continuum", func="SubmitSellIntent", args=["2", "500", "1800000"])`
   - Net LP desk obligations and clear the Walrasian batch:
     1. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/arena", func="NetLPDeskCredits", args=[])`
     2. `gno_call(profile="testnet", realm="gno.land/r/nym-continuum418/continuum", func="ClearBatch", args=["2"])`

## If anything fails

- `continuum: insufficient ugnot attached for buy intent` (`ErrInsufficientTx`): Recompute `reqQuote = ceil(amountBase * maxPrice / 1_000_000)` and pass `send="<reqQuote>ugnot"` on native `ugnot` markets.
- `continuum: market uses GRC20 quote token` / `continuum: market uses native ugnot quote`: Use `SubmitBuyIntentGRC20` + `DepositVaultQuoteGRC20` on GRC20-quoted markets, and `SubmitBuyIntent` + `DepositVaultQuote` on native `ugnot` markets.
- `continuum: pending intent queue cap reached` (`ErrIntentCapReached`): The 64-slot queue is full and your limit price does not beat the worst resting same-side order. Improve `maxPrice` (for buys) or `minPrice` (for sells) to evict the worst resting order, or call `ClearBatch` first.
- `continuum: invalid amount` (`ErrInvalidAmount`): Ensure buy intents meet `reqQuote >= 100` and sell intents specify `amountBase >= 10`.
- GRC20 allowance error: For `SubmitSellIntent` or `SubmitBuyIntentGRC20`, approve Continuum's main realm address `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu` (`chain.PackageAddress("gno.land/r/nym-continuum418/continuum")`). For `DepositVaultBase` or `DepositVaultQuoteGRC20`, approve the specific vault's isolated `SubAddr` returned by `GetVaultSnapshot(vaultID)`.
- Direct transfer sent to `v.SubAddr` not reflected in `QuoteBal` / `BaseBal`: Call `SyncVault(vaultID)` via `gno_call` to reconcile bank or GRC20 balances into the vault ledger.
- `ErrSessionExpired` / `ErrSessionWindowExceeded` / `ErrSessionRecipientDenied`: Check `GetSessionPolicySnapshot(owner, sessionKey)` via `gno_eval`, wait for `WindowBlocks` to advance, or ask the user to update the policy from their master account.
- Package `inert` on `onyx-1`: Newly deployed packages on `onyx-1` wait for GPAS (`https://gpas.onyx.testnets.gno.land/`) enablement before accepting calls. Verify status via `gno_read` before retrying.
