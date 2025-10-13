FactoryBot.define do
  factory :item do
    association :wishlist
    name { Faker::Commerce.product_name }
    description { Faker::Lorem.paragraph }
    url { Faker::Internet.url }
    price { Faker::Commerce.price(range: 10.0..500.0) }
    quantity { 1 }
    priority { [:low, :medium, :high].sample }

    trait :high_priority do
      priority { :high }
    end

    trait :with_url do
      url { Faker::Internet.url }
    end

    trait :with_claims do
      after(:create) do |item|
        create_list(:claim, 2, item: item)
      end
    end

    trait :fully_claimed do
      after(:create) do |item|
        create_list(:claim, item.quantity, item: item)
      end
    end
  end
end
