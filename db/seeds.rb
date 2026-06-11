user = User.find_or_create_by!(email: "demo@example.com")
Account.find_or_create_by!(user:) { |a| a.balance_cents = 1_000_000 }

Order.create!(idempotency_key: SecureRandom.hex, user: user, amount_cents: 1000_00)
