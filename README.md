# Continuum

Sequential AMMs execute swaps one by one inside a block, exposing orders to sandwich MEV and locking LPs into static bonding curves. Continuum clears orders in uniform-price Walrasian batches where every matched buyer, seller, and vault settles at a single equilibrium price `p*`. LPs deploy Go pricing curves inside isolated `cur.Sub("v/<id>")` vaults on Gno v1.8 (`onyx-1`), and the 128-bit solver settles both native `ugnot` and `GRC20/GRC20` pairs with zero coin or token dust.

## Live `onyx-1` endpoints

| Surface | URL / Path | Description |
|---|---|---|
| Clearinghouse realm | `https://onyx.testnets.gno.land/r/nym-continuum418/continuum` | Global market index, protocol fee telemetry, and Base64 SVG equilibrium surface |
| Market #1 (`EMBR/ugnot`) | `https://onyx.testnets.gno.land/r/nym-continuum418/continuum:market/1` | Native `ugnot` quote market, 3 `cur.Sub` vaults, pending CoW intents, and batch ledger |
| Market #2 (`EMBR/gnUSDC`) | `https://onyx.testnets.gno.land/r/nym-continuum418/continuum:market/2` | Pure `GRC20/GRC20` quote market, 2 `cur.Sub` vaults, and zero-dust GRC20 batch ledger |
| `gnomcp` `:agent` feed | `https://onyx.testnets.gno.land/r/nym-continuum418/continuum:agent` | Compact (`< 1.8 KB`) machine state and tool syntax without Base64 SVG |
| Arena sandbox and faucets | `https://onyx.testnets.gno.land/r/nym-continuum418/arena` | `EMBR` and `gnUSDC` mint faucets, 5-vault bootstrap harness, and LP desk netting |
| GRC20 registry (`EMBR`) | `https://onyx.testnets.gno.land/r/nt/grc20reg/v0:gno.land/r/nym-continuum418/arena.EMBR` | On-chain `grc20reg/v0` entry for `gno.land/r/nym-continuum418/arena.EMBR` |
| GRC20 registry (`gnUSDC`) | `https://onyx.testnets.gno.land/r/nt/grc20reg/v0:gno.land/r/nym-continuum418/arena.gnUSDC` | On-chain `grc20reg/v0` entry for `gno.land/r/nym-continuum418/arena.gnUSDC` |
| Parallax Audit #1 | `https://onyx.testnets.gno.land/r/nym-parallax804/parallax` | On-chain SHA-256 source attestation (`583ab757...27b1ab`) for `r/continuum` |
| Web Studio | `https://dev-shiki.github.io/continuum/` | Static dual-market terminal querying `rpc.onyx.testnets.gno.land:443` with Adena execution |

## Deployments on `onyx-1`

Namespace registration, package deployments, and SHA-256 source attestation under `@nym-continuum418` (`g19p8hvhucrsfr76yvzeut82k66arlgg4ddd0ckh`):

| Target | Height | Transaction Hash | Address / SHA-256 Digest |
|---|---:|---|---|
| `@nym-continuum418` namespace | `1619680` | `bAJwc/jv3DPegWdmnuq1u/grPs2ZGxEj3SHiGkUnbO4=` | Owner `g19p8hvhucrsfr76yvzeut82k66arlgg4ddd0ckh` |
| `gno.land/p/nym-continuum418/walras` | `1620092` | `82nsTMYFF/b2HYwMHNYPdUOMDS85BAF6PlJDsTNNEJU=` | SHA-256 `0dd2cba4045638f88206746c03ae2b9d6f48c663782488dd29f3be56ce4733aa` |
| `gno.land/p/nym-continuum418/laws` | `1620104` | `8tcktnEPFrIseXXBvjNzKYuipVos1yrAfI726MyVxAQ=` | SHA-256 `691ee2472dac143b3e6764a83f9c871665c7def4cfd8e12cf13fd28848f29376` |
| `gno.land/r/nym-continuum418/continuum` | `1620113` | `IcjPifMa6VBFneA6PG7jGJAPnAfW0UukXXkQ/rRj8sc=` | Hub `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu`, SHA-256 `583ab757481175a7dfc11442c07cc4bac8bfd69a6f1e552f6bb6a6aed127b1ab` |
| `gno.land/r/nym-continuum418/arena` | `1620127` | `k7pnuKgn+82Ad725kKnkTlQh9BF/MrEBi4GG0ztnQ0w=` | Arena `g13w0r5l04mprmlpftjzw409zxneym30g85gr4mp` (`EMBR` + `gnUSDC` issuer) |
| `r/nym-parallax804/parallax` Audit #1 | `1620268` | `eIDcBexnr0o1vfMVE9bY24y66Yj0DZHDYX4Vl30bYR4=` | Attests `r/nym-continuum418/continuum` SHA-256 `583ab757481175a7dfc11442c07cc4bac8bfd69a6f1e552f6bb6a6aed127b1ab` |

Isolated `cur.Sub("v/<id>")` functional vault sub-realms live across Market #1 and Market #2:

| Vault | Market | Manifold | Dedicated `SubAddr` | Post-Clearing Reserves |
|---|---|---|---|:---|
| Vault #1 | Market #1 (`EMBR/ugnot`) | `Avellaneda-Stoikov` | `g12wkajez90upcur7tnywl9nt7rs4dth8cdxpjqh` | `8,215 EMBR`, `105,712 ugnot` (`+2,000 ugnot` synced at H `1620263`) |
| Vault #2 | Market #1 (`EMBR/ugnot`) | `Concentrated-Band` | `g1u2pnvduwvz64grfcuawxzg5swl849a7fn2t4dp` | `11,185 EMBR`, `97,533 ugnot` |
| Vault #3 | Market #1 (`EMBR/ugnot`) | `Dutch-TWAMM` | `g1peetjaeve7s4megr8egcwp8mhhlx6sxjgedr0t` | `10,000 EMBR`, `100,000 ugnot` |
| Vault #4 | Market #2 (`EMBR/gnUSDC`) | `Avellaneda-Stoikov` | `g123p3e2pdnf6acq99hp5kkexqtpnvdkhhal95ln` | `8,286 EMBR`, `33,554 gnUSDC` |
| Vault #5 | Market #2 (`EMBR/gnUSDC`) | `Concentrated-Band` | `g1fwr95du0msh0pw9jrjr4twatwajthzuh8r4l6f` | `11,214 EMBR`, `27,476 gnUSDC` |

Testnet transactions on `onyx-1`:

| # | Call | Height | Transaction Hash | On-Chain Outcome |
|---:|---|---:|---|---|
| 1 | `BootstrapArena` | `1620229` | `VLNDbm6iJ6Wzsl9sa8QzoV2qU3RghaWGwzuIMlb8DvE=` | Attached `300,000 ugnot`, registered `EMBR` and `gnUSDC` in `grc20reg/v0`, seeded Market #1 + Vaults #1-#3 |
| 2 | `BootstrapGRC20Market` | `1620230` | `KmgxCThHD8suou817Nl31l0NVBxEt+fGj/ZqJV9nY0k=` | Opened pure `GRC20/GRC20` Market #2 (`EMBR/gnUSDC`, `20 bps`) and funded Vaults #4-#5 |
| 3 | `NetLPDeskCredits` | `1620231` | `96n+LbOU/SICirMUsA9+JZL2jp9vl8Y5xYcj5zPlPF4=` | Cleared `2,700 EMBR` (`75%` compression) across cyclic LP desk obligations via `nym-hypercycle327/flow` |
| 4 | `Faucet` | `1620232` | `u6TcHvhnoiDuuHtJqiTTGYNmNmsLm93X7BUFgEeeBMM=` | Minted `10,000 EMBR` to trader account |
| 5 | `FaucetUSDC` | `1620233` | `zT8cH6F3kUiI3lCfqon+2m9vr5ojde+5laH+dtjDudM=` | Minted `10,000 gnUSDC` to trader account |
| 6 | `Approve` | `1620249` | `I985TskFOsdYT+ARvdIpVQSTmOcKj49HqPHMLw9aTwQ=` | Approved `5,000 EMBR` allowance to Continuum hub `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu` |
| 7 | `SubmitSellIntent(1, 400, 1900000)` | `1620250` | `AfBhgm+QSuK6L7B5NdkqVJ0lEVAcnbxkOvQib0sQgQk=` | Escrowed `400 EMBR` sell limit intent (`>= 1.9000 ugnot`) in Market #1 |
| 8 | `SubmitBuyIntent(1, 1000, 2600000)` | `1620251` | `Fc8hmCeVVhIRHkx1Tb6UW0Kz5MEFfhJYPi2rAuvNZag=` | Escrowed `2,600 ugnot` buy limit intent (`1,000 EMBR <= 2.6000 ugnot`) in Market #1 |
| 9 | `ClearBatch(1)` | `1620252` | `djabSnjQqj0hJwc1pH4c/bkeC/BRxkyHIwt2ec3iGMA=` | Settled Market #1 (`EMBR/ugnot`) at uniform `p* = 2.0814`, `2,185 EMBR` matched, `0` dust |
| 10 | `ApproveUSDC` | `1620253` | `9cSbm1g54Ypnpob2GAtHx+xbLNsTR4DKXaYCNjiztyg=` | Approved `5,000 gnUSDC` allowance to Continuum hub `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu` |
| 11 | `SubmitBuyIntentGRC20(2, 800, 2500000)` | `1620254` | `SDsvTg1p62VWf0/92dpApAFVx5E/aFKleWmiLGW3pxM=` | Escrowed `2,000 gnUSDC` pure-GRC20 buy intent (`800 EMBR <= 2.5000 gnUSDC`) in Market #2 |
| 12 | `SubmitSellIntent(2, 300, 1850000)` | `1620255` | `USVBxEmb+Gvow7NwzgoRRYy/EIggKaQ+Oibs9j9Wu0c=` | Escrowed `300 EMBR` sell limit intent (`>= 1.8500 gnUSDC`) in Market #2 |
| 13 | `ClearBatch(2)` | `1620256` | `WyGSLvIjms+ZkK99ft3m8fdl6y01ZHFUH8uybRPUeMs=` | Settled Market #2 (`EMBR/gnUSDC`) at uniform `p* = 2.0785`, `2,014 EMBR` matched for `4,187 gnUSDC`, `0` dust |
| 14 | `SyncVault(1)` | `1620263` | `FxAHqsvtQ4BTwuLL+x0ofY04wCX26+OI6eIuPCqzQpo=` | Reconciled `+2,000 ugnot` direct transfer sent to Vault #1 (`g12wkajez90upcur7tnywl9nt7rs4dth8cdxpjqh`) |

## 128-bit Walrasian solver and sealed pricing manifolds

Prices are scaled by `walras.PriceScale = 1_000_000` (`2.0814` quote/base = `2_081_400`) and fees by `BpsScale = 10_000`. Each active vault and resting trader intent exposes a monotonically non-increasing signed base demand `D_i(p)`, where `D_i(p) > 0` buys base and `D_i(p) < 0` sells base.

`walras.EffectiveDemand` clamps raw demand to available `QuoteBudget` (computed with 128-bit `MulDivDown` and checked against `MulDivUp` ceil cost so buyers never exceed escrowed quote) and `MaxSell` base inventory, clamping two's-complement `minInt64` edge cases without overflow. `walras.Solve` verifies boundary feasibility on `[pMin, pMax]` (`[500_000, 5_000_000]` on Markets #1 and #2) and bisects `Z(p) = B(p) - S(p)` in at most 64 integer steps, picking the equilibrium `p*` that maximizes `min(B(p), S(p))` and minimizes `|Z(p)|`.

When one side exceeds `matched = min(B(p*), S(p*))`, `allocateProRata` accumulates side weights in 128-bit unsigned integers (`sumHi`, `sumLo`) and distributes integer remainders deterministically in index order so `sum(buyAlloc) == matched == sum(sellAlloc)`. Buyers pay `ceil(qty * p* / 1e6)` (`MulDivUp`), while sellers receive `floor(qty * p* / 1e6)` (`MulDivDown`) minus `ceil(gross * feeBps / 10_000)`. Because buyer debits round up and seller credits round down, `GrossQuote >= NetQuotePaidOut` holds on every batch, and `ProtocolFee = GrossQuote - NetQuotePaidOut` absorbs exact fees plus integer rounding surplus with zero dust left in the hub. Partially filled intents stay queued in `m.PendingIntents` with their unfilled base and unspent escrow intact (`r/continuum/batch.gno`).

`gno.land/p/nym-continuum418/laws` provides five constructor-sealed pricing manifolds:

1. `AvellanedaStoikov`: shifts reservation price `r = refPrice -/+ skewShift` linearly with inventory imbalance `VaultBase - targetBase`, quoting symmetric half-spreads around `r` within a per-batch `maxClip` bound.
2. `ConcentratedBand`: targets base inventory `totalBase * (priceMax - p) / (priceMax - priceMin)` across `[priceMin, priceMax]` and trades `targetBase(p) - VaultBase`.
3. `DutchTWAMM`: interpolates limit price from `startPrice` to `endPrice` and unlocked volume across `[startHeight, endHeight]` directly from `ctx.BlockHeight`, subtracting `ctx.CumulativeFilled` so multi-batch fills never exceed `totalQty` and need zero external keepers.
4. `PiecewiseLadder`: evaluates up to 16 discrete `(Price, Qty)` bid/ask knots using separate saturating `int64` buy and sell accumulators so knot ordering cannot break monotonicity near `MaxInt64`.
5. `CompositeLaw`: forms the algebraic sum `Sum(a, b)` of canonical laws while capping total leaf count at `MaxCompositeLeaves = 8` to block exponential diamond-DAG gas blowups.

## Anti-griefing priority eviction and cross-side parity

Bounding batch gas requires a fixed queue cap (`MaxPendingIntents = 64`), which in naive batch auctions lets an attacker stuff all 64 slots with minimum-size out-of-the-money orders to freeze trader submissions. Continuum pairs anti-dust minimums (`MinIntentQuote = 100` quote units, `MinIntentBase = 10` base units) with `tryEvictWorstIntent` (`r/continuum/batch.gno`):

1. Cross-side parity rule (`> 32` slots): if resting buys occupy more than `MaxPendingIntents / 2` (`32`) slots when a sell arrives (or resting sells occupy `> 32` slots when a buy arrives), Continuum unconditionally evicts the worst resting order on the over-represented side. Neither side of the book can starve out opposing liquidity.
2. Same-side price-priority rule: when neither side exceeds 32 slots, an incoming buy with `maxPrice > worstBuy.LimitPrice` or an incoming sell with `minPrice < worstSell.LimitPrice` evicts the least competitive same-side order (breaking ties by smaller escrow/amount and older `ID`). Uncompetitive orders that fail to improve on the worst resting price abort with `ErrIntentCapReached`.
3. Full automatic escrow refund: before inserting the incoming order, `tryEvictWorstIntent` increments `m.EvictedCount`, emits `IntentEvicted`, and transfers 100% of the evicted order's remaining `ugnot`, GRC20 quote, or GRC20 base escrow back to `worst.Owner`.

## Dual-mode quote engine (`ugnot` and `GRC20/GRC20`)

Each `Market` supports either native bank `ugnot` (`CreateMarket`, `QuoteToken == nil`, `QuoteDenom = "ugnot"`) or a GRC20 quote asset (`CreateGRC20Market`, `QuoteToken != nil`, rejecting `baseToken == quoteToken`). Quote transfers inside `ClearBatch`, `CancelIntent`, `WithdrawVault`, and `tryEvictWorstIntent` route through `sendQuoteFromSub` and `sendQuoteFromHub`, using `banker.BankerTypeRealmSend` for `ugnot` markets and `m.QuoteToken.RealmTeller(0, sub/cur)` for `GRC20/GRC20` markets.

Entrypoints enforce explicit mode checks (`ErrGRC20QuoteMarket` and `ErrNativeQuoteMarket`): native markets accept `SubmitBuyIntent` (`-send <reqQuote>ugnot`), `DepositVaultQuote`, and `WithdrawProtocolFees`, whereas GRC20-quoted markets accept `SubmitBuyIntentGRC20` (pulling exact `reqQuote = MulDivUp(amountBase, maxPrice, 1e6)` via `TransferFrom`), `DepositVaultQuoteGRC20`, and `WithdrawMarketQuoteFees`.

Between batches on native `ugnot` markets, `continuum.Flash` (`r/continuum/flash.gno`) lends `ugnot` from a vault's isolated `SubAddr` into a caller's lexical `func()` closure (for `MsgRun` scripts such as `scripts/msgrun_flash_arb.gno` or cross-realm callers), asserting post-callback bank solvency `balAfter >= balBefore + fee` (`5 bps`, minimum `1 ugnot`) with 100% of the fee credited to the LP vault. In `r/arena`, `NetLPDeskCredits` calls `gno.land/p/nym-hypercycle327/flow.CancelCycles` to cancel cyclic inter-desk `EMBR` rebalance obligations across the seeded vaults before batch settlement.

## Interrealm-v2 guards, `cur.Sub` vaults, and `SessionPolicy`

`laws.Law.Demand(price, ctx)` takes a pure value `MarketContext` struct and never receives a `realm` capability, preventing Class 1a/1b `cur` disclosure. Crossing entrypoints verify live caller identity via `guard.VerifyLiveCaller(0, cur)` (`gno.land/p/nym-parallax804/guard`, checking `rlm.IsCurrent()` and `rlm.Previous().Address()`) and pass explicit `(0, sub)` or `(0, cur)` capability tokens into `grc20.RealmTeller` to prevent Class 2 designation forgery.

`laws.IsCanonical` uses a concrete nominal type switch paired with an unexported `valid` constructor seal, unexported fields, and defensive `Clone()` on `CreateVault` and `UpdateVaultLaw`. Struct-embedding bypasses (Class 3) and zero-literal curves are rejected at registration, and vault demand evaluation runs inside `panictoerr.PanicToError` so an arithmetic fault in one curve cannot halt settlement for other participants.

Every vault derives a dedicated sub-realm `sub := cur.Sub("v/" + id)` with its own bank and GRC20 address (`v.SubAddr`), segregating LP inventory from intent escrows and protocol fees held at `cur.Address()`. `SyncVault` reconciles direct `ugnot` or GRC20 transfers sent straight to `v.SubAddr`, `CloseEmptyVault` verifies zero tracked and live balances before freeing a market slot, and payable entrypoints observe `banker.BankerTypeOriginSend` to satisfy Gno v1.8 `UnobservedSendError`.

`r/continuum/session_guard.gno` adds realm-level spend limits over `runtime.GetSessionInfo()`. Policies are keyed by `owner|sessionKey` so third parties cannot squat or frontrun another account's delegated key. `ConfigureSessionPolicy` and `RevokeSessionPolicy` reject delegated calls (`isSession == true`, `ErrSessionSelfEscalation`), while `enforceSessionGuard` checks Unix/block expiry, recipient allowlists, and rolling `WindowBlocks` spend caps across `WithdrawVault`, `SubmitBuyIntent`, `SubmitBuyIntentGRC20`, `SubmitSellIntent`, `WithdrawProtocolFees`, `WithdrawMarketQuoteFees`, and `UpdateVaultLaw`.

## `gnomcp` agent workflow and running tests

`skills/continuum/SKILL.md` specifies the read-eval-auth-write loop for `gnomcp` agents:

1. Query `gno_render(realm="gno.land/r/nym-continuum418/continuum", path="agent")` (and `arena` with `path="agent"`) to read compact (`< 1,800` bytes) market state, eviction counts, and vault `SubAddr` balances without pulling Base64 SVG charts into model context.
2. Call `gno_eval` on `PreviewEquilibrium(marketID)`, `GetMarketQuoteInfo(marketID)`, `GetVaultSnapshot(vaultID)`, or `GetSessionPolicySnapshot(owner, sessionKey)` for zero-gas pre-trade quotes.
3. Check `gno_auth_status()` before any write call, prompting `gno_session_propose` if no session is active.
4. Execute native `ugnot` buys (`SubmitBuyIntent`) or `GRC20/GRC20` buys (`ApproveUSDC` to `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu` followed by `SubmitBuyIntentGRC20`) and settle via `ClearBatch` within `SessionPolicy` rolling caps.

To run all `25/25` Gno unit tests (`8` in `./p/walras`, `6` in `./p/laws`, `10` in `./r/continuum`, `1` in `./r/arena`), point `GNOROOT` at a `gnolang/gno` v1.8.0 checkout and fetch the `onyx-1` peer dependencies (`gno.land/p/nym-parallax804/guard` and `gno.land/p/nym-hypercycle327/flow`):

```bash
export GNOROOT=/path/to/gno-v1.8.0

# Using Make
make download && make test

# Without Make
(cd ./p/laws && gno mod download -remote-overrides "gno.land=https://rpc.onyx.testnets.gno.land:443")
(cd ./r/continuum && gno mod download -remote-overrides "gno.land=https://rpc.onyx.testnets.gno.land:443")
(cd ./r/arena && gno mod download -remote-overrides "gno.land=https://rpc.onyx.testnets.gno.land:443")
gno test -v ./p/walras ./p/laws ./r/continuum ./r/arena
```

### `gnokey` CLI quickstart on `onyx-1`

Buy `EMBR` directly with native `ugnot` on Market #1 (`send >= ceil(qty * maxPrice / 1e6)` and `>= 100ugnot`):

```bash
gnokey maketx call -pkgpath gno.land/r/nym-continuum418/continuum \
  -func SubmitBuyIntent -args 1 -args 500 -args 2400000 -send 1200ugnot \
  -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>
```

Buy `EMBR` with `gnUSDC` on pure `GRC20/GRC20` Market #2 (claim faucet `gnUSDC`, approve Continuum hub `g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu`, and submit non-payable `SubmitBuyIntentGRC20`):

```bash
gnokey maketx call -pkgpath gno.land/r/nym-continuum418/arena \
  -func FaucetUSDC -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>

gnokey maketx call -pkgpath gno.land/r/nym-continuum418/arena \
  -func ApproveUSDC -args g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu -args 1200 \
  -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>

gnokey maketx call -pkgpath gno.land/r/nym-continuum418/continuum \
  -func SubmitBuyIntentGRC20 -args 2 -args 500 -args 2400000 \
  -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>
```

Sell `EMBR` on Market #1 or Market #2 (`qty >= 10`) and clear the Walrasian batch (`-gas-wanted 95000000` covers multi-vault `cur.Sub` transfers):

```bash
gnokey maketx call -pkgpath gno.land/r/nym-continuum418/arena \
  -func Faucet -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>

gnokey maketx call -pkgpath gno.land/r/nym-continuum418/arena \
  -func Approve -args g1mfh6ks7gaqd6faksmsywy783uvxn0a052d0zgu -args 500 \
  -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>

gnokey maketx call -pkgpath gno.land/r/nym-continuum418/continuum \
  -func SubmitSellIntent -args 1 -args 500 -args 1800000 \
  -gas-fee 200000ugnot -gas-wanted 35000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>

gnokey maketx call -pkgpath gno.land/r/nym-continuum418/continuum \
  -func ClearBatch -args 1 \
  -gas-fee 500000ugnot -gas-wanted 95000000 \
  -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>
```
