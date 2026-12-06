FactoryBot.define do
  factory :review do
    association :space
    association :user
    rating { 5 }
    comment { "Fantastic lighting, rock-solid Wi-Fi, and seamless check-in experience." }
  end
end
