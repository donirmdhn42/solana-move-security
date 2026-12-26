/// Fictional Harborlight module (Aptos Move) — minimal shape for a
/// `#[test]` scaffold. Not a real protocol; not compiled or run here.
///
/// Suspected-bug shape being modelled: `withdraw` pays `Coin<AptosCoin>`
/// out of a resource stored under the authority's account, without
/// checking that the signer *is* that authority. Adapt names, types, and
/// checks to the audited package before concluding anything.
module harborlight::harbor {
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::coin::{Self, Coin};
    use std::signer;

    /// Vault resource stored under the authority's account.
    struct Harbor has key {
        funds: Coin<AptosCoin>,
    }

    const E_NOT_AUTHORITY: u64 = 0;
    const E_INSUFFICIENT_FUNDS: u64 = 1;

    /// Store a funded Harbor under the caller's account. Test fixture helper.
    public entry fun create(authority: &signer, funds: Coin<AptosCoin>) {
        move_to(authority, Harbor { funds });
    }

    /// Withdraw `amount` from the Harbor stored under `vault_owner`.
    ///
    /// NOTE: the signer assert below is the *correct* behaviour shown for
    /// contrast. In the suspected-vulnerable variant it is missing, so any
    /// signer can drain another account's Harbor — that is what the test
    /// probes. Mirror the audited source exactly when adapting; do not
    /// edit the target module to make a test pass.
    public fun withdraw(
        caller: &signer,
        vault_owner: address,
        amount: u64,
    ): Coin<AptosCoin> acquires Harbor {
        assert!(signer::address_of(caller) == vault_owner, E_NOT_AUTHORITY);
        let harbor = borrow_global_mut<Harbor>(vault_owner);
        assert!(coin::value(&harbor.funds) >= amount, E_INSUFFICIENT_FUNDS);
        coin::extract(&mut harbor.funds, amount)
    }

    public fun funds_value(vault_owner: address): u64 acquires Harbor {
        coin::value(&borrow_global<Harbor>(vault_owner).funds)
    }
}
