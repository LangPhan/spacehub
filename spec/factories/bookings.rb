FactoryBot.define do
  factory :booking do
    association :space
    association :customer, factory: :user
    start_time { 2.days.from_now.change(hour: 10, min: 0) }
    end_time { 2.days.from_now.change(hour: 13, min: 0) }
    guests_count { 4 }
    status { :pending }
    payment_status { :unpaid }
    sequence(:stripe_session_id) { |n| "cs_test_#{n}_#{SecureRandom.hex(4)}" }

    trait :confirmed_paid do
      status { :confirmed }
      payment_status { :paid }
      confirmed_at { Time.current }
      sequence(:stripe_payment_intent_id) { |n| "pi_test_#{n}" }
    end
  end
end
