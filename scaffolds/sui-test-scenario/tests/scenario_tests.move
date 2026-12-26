/// Fictional Harborlight scenario tests (Sui `test_scenario`).
/// SKELETON ONLY: not compiled or run. Adapt module/function names and
/// object types to the audited package.
#[test_only]
module harborlight::scenario_tests {
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::test_scenario as ts;
    use harborlight::harbor::{Self, Harbor};

    const AUTHORITY: address = @0xA11CE;
    const ATTACKER: address = @0xBAD;
    const VAULT_AMOUNT: u64 = 2_000_000_000; // 2 SUI in MIST
    const WITHDRAW_AMOUNT: u64 = 500_000_000; // 0.5 SUI in MIST

    /// Exploit shape: attacker (not the stored authority) withdraws and
    /// receives a Coin<SUI>. Against the *correct* `harbor.move` in this
    /// scaffold this should abort — it only passes against a variant
    /// missing the authority check, which is the point of the probe.
    #[test]
    fun unauthorized_withdraw_takes_coin() {
        let mut scenario = ts::begin(AUTHORITY);

        // Precondition: funded shared Harbor owned (logically) by AUTHORITY.
        {
            let funds = coin::mint_for_testing<SUI>(VAULT_AMOUNT, ts::ctx(&mut scenario));
            harbor::create_and_share(funds, AUTHORITY, ts::ctx(&mut scenario));
        };

        // Attacker calls withdraw.
        ts::next_tx(&mut scenario, ATTACKER);
        {
            let mut harbor = ts::take_shared<Harbor>(&scenario);
            let before = harbor::funds_value(&harbor);
            let loot: Coin<SUI> = harbor::withdraw(
                &mut harbor,
                WITHDRAW_AMOUNT,
                ts::ctx(&mut scenario),
            );

            // Impact assertion (Coin<SUI> / MIST): exact amounts both sides.
            assert!(coin::value(&loot) == WITHDRAW_AMOUNT, 100);
            assert!(harbor::funds_value(&harbor) == before - WITHDRAW_AMOUNT, 101);

            transfer::public_transfer(loot, ATTACKER);
            ts::return_shared(harbor);
        };

        ts::end(scenario);
    }

    /// Control case: precondition removed — Harbor holds 0 MIST.
    /// The same withdraw must abort (insufficient funds / authority),
    /// and no Coin may be produced. `expected_failure` encodes that;
    /// if this test ever passes *without* aborting, the exploit test
    /// above proves nothing.
    #[test]
    #[expected_failure]
    fun control_empty_vault_withdraw_fails() {
        let mut scenario = ts::begin(AUTHORITY);

        {
            let funds = coin::mint_for_testing<SUI>(0, ts::ctx(&mut scenario));
            harbor::create_and_share(funds, AUTHORITY, ts::ctx(&mut scenario));
        };

        ts::next_tx(&mut scenario, ATTACKER);
        {
            let mut harbor = ts::take_shared<Harbor>(&scenario);
            let loot: Coin<SUI> = harbor::withdraw(
                &mut harbor,
                WITHDRAW_AMOUNT,
                ts::ctx(&mut scenario),
            );
            // Unreachable if the control holds.
            transfer::public_transfer(loot, ATTACKER);
            ts::return_shared(harbor);
        };

        ts::end(scenario);
    }
}
