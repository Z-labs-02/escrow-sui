module escrow::escrow;

use sui::balance::{Self, Balance};
use std::type_name::{Self, TypeName};
use sui::coin::Coin;

public struct Escrow<phantom CoinA, phantom CoinB> has key {
    id: UID,
    deposit: Balance<CoinA>,
    requested_amount: u64,
    requested_coin_type: TypeName,
    receive: Balance<CoinB>,
    creator: address, 
}

public fun create_escrow<CoinA, CoinB>(
    deposit_coin: Coin<CoinA>,
    request_amount: u64,
    ctx: &mut TxContext,
): Escrow<CoinA, CoinB> {
    let sender = ctx.sender(); // address yang panggil function ini

    let escrow = Escrow<CoinA, CoinB> {
        id: object::new(ctx),
        deposit: deposit_coin.into_balance(),
        requested_coin_type: type_name::with_defining_ids<CoinB>(),
        requested_amount: request_amount,
        receive: balance::zero(),
        creator: sender,
    };

    escrow
}

public fun accept_escrow<CoinA, CoinB>(
    escrow: &mut Escrow<CoinA, CoinB>,
    deposit_coin: Coin<CoinB>,
    ctx: &mut TxContext,
): Coin<CoinA> {
    assert!(deposit_coin.value() == escrow.requested_amount, 0); // pastikan bahwa amount sudah sesuai dengan yang di request
    assert!(escrow.requested_coin_type == type_name::with_defining_ids<CoinB>(), 1); // pastikan bahwa tipe coin sama
    
    balance::join(&mut escrow.receive, deposit_coin.into_balance()); // masukin coin bob kedalam object

    // karena semua syarat sudah terpenuhi, berikan Bob coin dari Alice
    let coin_a_amount = escrow.deposit.value();
    let coin_a = escrow.deposit.split(coin_a_amount);

    coin_a.into_coin(ctx)
}

public fun complete_escrow<CoinA, CoinB>(
    escrow: &mut Escrow<CoinA, CoinB>,
    ctx: &mut TxContext,
): Coin<CoinB> {
    let sender = ctx.sender();
    assert!(sender == escrow.creator, 0); // pastikan bahwa sender sama dengan yang panggil func

    let coin_b = escrow.receive.split(escrow.requested_amount);
    coin_b.into_coin(ctx)
}

// @TODO: buat function untuk cancel_escrow(). sehingga alice bisa membatalkan escrow yang tidak diresponse bob