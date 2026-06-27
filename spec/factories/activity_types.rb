FactoryBot.define do
  factory :activity_type do
    user
    sequence(:name) { |n| "Type #{n}" }
    color { "#2563eb" }
    icon { "🏃" }
  end
end
