/// Fictional Harborlight tests (Aptos Move `#[test]`).
/// SKELETON ONLY: not compiled or run. Adapt module/function names and
/// coin types to the audited package.
#[test_only]
module harborlight::harbor_tests {
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::coin::{Self, Coin};
    use harborlight::harbor;

    const VAULT_AMOUNT: u64 = 200_000_000; // 2 APT in octas
    const WITHDRAW_AMOUNT: u64 = 50_000_000; // 0.5 APT in octas

    /// Exploit shape: attacker signer withdraws from the authority's
    /// Harbor and receives Coin<AptosCoin>. Against the *correct*
    /// `harbor.move` in this scaffold this should abort — it only passes
    /// against a variant missing the signer check, which is the probe.
    #[test(authority = @0xA11CE, attacker = @0xBAD)]
    fun unauthorized_withdraw_takes_coin(
        authority: &signer,
        attacker: &signer,
    ) {
        // Precondition: funded Harbor under the authority's account.
        // NOTE: mint_for_testing-style helpers vary by framework version;
        // use the audited package's test coin setup if this differs.
        let funds: Coin<AptosCoin> = coin::zero<AptosCoin>();
        // TODO: fund `funds` to VAULT_AMOUNT via the framework's test
        // mint capability (e.g. aptos_coin::mint_for_test) before create.
        let _ = VAULT_AMOUNT;
        harbor::create(authority, funds);

        let before = harbor::funds_value(@0xA11CE);
        let loot = harbor::withdraw(attacker, @0xA11CE, WITHDRAW_AMOUNT);

        // Impact assertion (Coin<AptosCoin> / octas): exact amounts.
        assert!(coin::value(&loot) == WITHDRAW_AMOUNT, 100);
        assert!(harbor::funds_value(@0xA11CE) == before - WITHDRAW_AMOUNT, 101);

        // Test-only cleanup: destroy the extracted coin.
        coin::destroy_zero(loot); // TODO: burn/merge if non-zero in real run
    }

    /// Control case: precondition removed — Harbor holds 0 octas.
    /// The same withdraw must abort and produce no Coin.
    /// `expected_failure` encodes that; if it ever passes without
    /// aborting, the exploit test above proves nothing.
    #[test(authority = @0xA11CE, attacker = @0xBAD)]
    #[expected_failure]
    fun control_empty_vault_withdraw_fails(
        authority: &signer,
        attacker: &signer,
    ) {
        harbor::create(authority, coin::zero<AptosCoin>());
        let loot = harbor::withdraw(attacker, @0xA11CE, WITHDRAW_AMOUNT);
        coin::destroy_zero(loot); // unreachable if the control holds
    }
}
