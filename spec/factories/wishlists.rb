FactoryBot.define do
  factory :wishlist do
    title { Faker::Lorem.words(number: 3).join(" ").titleize }
    description { Faker::Lorem.paragraph }
    user { nil }

    trait :with_password do
      password { "securepassword123" }
    end

    trait :with_user do
      association :user
    end

    trait :with_items do
      after(:create) do |wishlist|
        create_list(:item, 3, wishlist: wishlist)
      end
    end
  end
end
