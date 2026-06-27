FactoryBot.define do
  factory :activity do
    user
    # Keep the activity_type owned by the same user (model enforces this).
    activity_type { association :activity_type, user: user }
    performed_on { Date.current }
    duration_minutes { 30 }
    distance_unit { "km" }
  end
end
