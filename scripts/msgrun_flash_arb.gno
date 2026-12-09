// Ephemeral MsgRun script demonstrating contractless lexical-closure Flash Liquidity
// against Vault #1's isolated cur.Sub("v/1") sub-realm bank account on Gno v1.8.
//
// Run with MsgRun:
//
//	gnokey maketx run -send 10ugnot -gas-fee 1000000ugnot -gas-wanted 10000000 \
//	  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
//	  -broadcast <your-key> scripts/msgrun_flash_arb.gno
package main

import (
	"chain"
	"chain/banker"

	"gno.land/r/nym-continuum418/continuum"
)

func main(cur realm) {
	const vaultID uint64 = 1
	const borrowAmt int64 = 10_000
	const feeAmt int64 = 10 // >= 5 bps (5 ugnot)

	// Observe the -send 10ugnot envelope so Gno v1.8 UnobservedSendError is satisfied.
	if cur.Previous().IsUserCall() {
		ob := banker.NewBanker(banker.BankerTypeOriginSend, cur)
		ob.SendCoins(cur.Address(), cur.Address(), chain.Coins{})
	}

	_, subAddr, _, _, _, _ := continuum.GetVaultSnapshot(vaultID)
	rb := banker.NewBanker(banker.BankerTypeRealmSend, cur)

	// Borrow 10,000 ugnot from Vault #1 inside a lexical closure without deploying a contract.
	continuum.Flash(cross(cur), vaultID, borrowAmt, func() {
		// Arbitrage external realms here before returning principal + fee to Vault #1's sub-realm.
		rb.SendCoins(cur.Address(), subAddr, chain.Coins{{Denom: "ugnot", Amount: borrowAmt + feeAmt}})
	})
}
