extends GutTest
## Wallet rules: placing a bet and the spin guard.

func test_should_deduct_bet_when_bet_is_placed() -> void:
	var wallet := Wallet.new(100, 30)

	wallet.place_bet()

	assert_eq(wallet.balance, 70)


func test_should_not_allow_spin_when_balance_is_below_bet() -> void:
	var wallet := Wallet.new(29, 30)

	assert_false(wallet.can_spin())