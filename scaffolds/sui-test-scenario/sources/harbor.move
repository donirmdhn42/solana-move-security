/// Fictional Harborlight module (Sui Move) — minimal shape for a
/// test-scenario scaffold. Not a real protocol; not compiled or run here.
///
/// Suspected-bug shape being modelled: `withdraw` takes a shared `Harbor`
/// object and pays out `Coin<SUI>` to whoever calls it, without checking
/// the caller against a stored authority / capability. Adapt names, types,
/// and checks to the audited package before concluding anything.
module harborlight::harbor {
    use sui::balance::{Self, Balance};
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;

    /// Shared vault holding a SUI balance.
    public struct Harbor has key {
        id: UID,
        funds: Balance<SUI>,
        // TODO (audited code): is there an `authority: address` field,
        // and is it actually compared against `ctx.sender()`?
        authority: address,
    }

    const ENotAuthority: u64 = 0;
    const EInsufficientFunds: u64 = 1;

    /// Create and share a funded Harbor. Test fixture helper.
    public fun create_and_share(
        funds: Coin<SUI>,
        authority: address,
        ctx: &mut TxContext,
    ) {
        let harbor = Harbor {
            id: object::new(ctx),
            funds: coin::into_balance(funds),
            authority,
        };
        transfer::share_object(harbor);
    }

    /// Withdraw `amount` as a Coin<SUI> to the caller.
    ///
    /// NOTE: the authority assert below is the *correct* behaviour shown
    /// for contrast. In the suspected-vulnerable variant it is missing or
    /// compares the wrong value — that is what the scenario test probes.
    /// Do not ship this file as "the vulnerable code"; mirror the audited
    /// source exactly when adapting.
    public fun withdraw(
        harbor: &mut Harbor,
        amount: u64,
        ctx: &mut TxContext,
    ): Coin<SUI> {
        assert!(ctx.sender() == harbor.authority, ENotAuthority);
        assert!(balance::value(&harbor.funds) >= amount, EInsufficientFunds);
        let taken = balance::split(&mut harbor.funds, amount);
        coin::from_balance(taken, ctx)
    }

    public fun funds_value(harbor: &Harbor): u64 {
        balance::value(&harbor.funds)
    }
}
