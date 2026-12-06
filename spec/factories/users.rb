FactoryBot.define do
  factory :user do
    full_name { Faker::Name.name }
    sequence(:email) { |n| "user#{n}@spacehub.io" }
    password { "Password123!" }
    password_confirmation { "Password123!" }
    role { :customer }
    phone { "+65 9123 4567" }

    trait :host do
      role { :host }
    end

    trait :admin do
      role { :admin }
    end
  end
end
