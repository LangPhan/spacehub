FactoryBot.define do
  factory :space do
    association :host, factory: %i[user host]
    sequence(:name) { |n| "Marina Loft #{n}" }
    description { "Modern collaborative workspace with high-speed fiber and ergonomic furniture." }
    category { :coworking }
    capacity { 16 }
    hourly_rate { 85.00 }
    currency { "SGD" }
    address { "10 Marina Boulevard" }
    city { "Singapore" }
    country { "Singapore" }
    latitude { 1.2809 }
    longitude { 103.8545 }
    status { :published }

    trait :draft do
      status { :draft }
    end

    trait :hanoi do
      address { "54 Lieu Giai, Ba Dinh" }
      city { "Hanoi" }
      country { "Vietnam" }
      latitude { 21.0319 }
      longitude { 105.8126 }
    end
  end
end
