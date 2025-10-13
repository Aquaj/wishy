FactoryBot.define do
  factory :claim do
    association :item
    claimer_name { Faker::Name.name }
    note { Faker::Lorem.sentence }
    session_id { SecureRandom.hex(16) }

    trait :authenticated do
      association :user
      session_id { nil }
    end

    trait :with_note do
      note { Faker::Lorem.paragraph }
    end
  end
end
