#[test_only]
module escrow::escrow_tests;

use sui::test_scenario;
use escrow::escrow;
use sui::coin;
use sui::test_utils;

public struct USDC has drop {}
public struct BTC has drop {}

#[test]
fun test_escrow_success() {
    let alice_addr = @0xA;
    let bob_addr = @0xB;
    
    let mut scenario_value = test_scenario::begin(alice_addr);
    let scenario = &mut scenario_value;

    let coin_alice_amount = 1_000;
    let coin_bob_amount = 2;

    let coin_alice = coin::mint_for_testing<USDC>(coin_alice_amount, test_scenario::ctx(scenario));

    let mut escrow = escrow::create_escrow<USDC, BTC>(
        coin_alice, 
        coin_bob_amount, 
        test_scenario::ctx(scenario)
    );

    test_scenario::next_tx(scenario, bob_addr);
    let coin_bob = coin::mint_for_testing<BTC>(coin_bob_amount, test_scenario::ctx(scenario));
    let coin_bob_received = escrow::accept_escrow<USDC, BTC>(
        &mut escrow,
        coin_bob,
        test_scenario::ctx(scenario)
    );
    // pastikan bahwa bob menerima sesuai dengan yang alice deposit
    assert!(coin_bob_received.value() == coin_alice_amount, 0);
    coin::burn_for_testing(coin_bob_received);

    test_scenario::next_tx(scenario, alice_addr);
    let coin_alice_received = escrow::complete_escrow(
        &mut escrow, 
        test_scenario::ctx(scenario)
    );
    assert!(coin_alice_received.value() == coin_bob_amount, 0);
    // pastikan bahwa alice menerima sesuai dengan yang bob deposit
    coin::burn_for_testing(coin_alice_received);

    test_utils::destroy(escrow);
    test_scenario::end(scenario_value);
}


#[test, expected_failure(abort_code = 0)]
fun test_escrow_bob_amount_not_enough() {
    let alice_addr = @0xA;
    let bob_addr = @0xB;
    
    let mut scenario_value = test_scenario::begin(alice_addr);
    let scenario = &mut scenario_value;

    let coin_alice_amount = 1_000;
    let alice_requested_amount = 100;
    let coin_bob_amount = 10;

    let coin_alice = coin::mint_for_testing<USDC>(coin_alice_amount, test_scenario::ctx(scenario));

    let mut escrow = escrow::create_escrow<USDC, BTC>(
        coin_alice, 
        alice_requested_amount, 
        test_scenario::ctx(scenario)
    );

    test_scenario::next_tx(scenario, bob_addr);
    let coin_bob = coin::mint_for_testing<BTC>(coin_bob_amount, test_scenario::ctx(scenario));
    let coin_bob_received = escrow::accept_escrow<USDC, BTC>(
        &mut escrow,
        coin_bob,
        test_scenario::ctx(scenario)
    );
    coin::burn_for_testing(coin_bob_received);

    test_utils::destroy(escrow);
    test_scenario::end(scenario_value);
}

// @TODO: buat unit test lebih banyak. (negative/positive)