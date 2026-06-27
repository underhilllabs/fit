# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# A demo account for local exploration. Sign in with demo@fitly.test / password.
if Rails.env.local?
  user = User.find_or_create_by!(email_address: "demo@fitly.test") do |u|
    u.password = "password"
    u.password_confirmation = "password"
  end
  # The after_create hook seeds the default activity types for new users.

  types = user.activity_types.index_by(&:name)

  if user.activities.none?
    samples = [
      [ "Weight Lifting", 0,  60, nil ],
      [ "Running",        1,  35, 6.4 ],
      [ "Cycling",        3,  75, 24.0 ],
      [ "Swimming",       5,  40, 1.5 ],
      [ "Walking",        6,  50, 4.2 ],
      [ "Running",        8,  30, 5.0 ],
      [ "Weight Lifting", 10, 55, nil ],
      [ "Cycling",        12, 90, 30.5 ]
    ]

    samples.each do |type_name, days_ago, minutes, distance|
      user.activities.create!(
        activity_type: types.fetch(type_name),
        performed_on: Date.current - days_ago,
        duration_minutes: minutes,
        distance: distance
      )
    end
  end

  puts "Seeded demo user demo@fitly.test (password: password) with #{user.activities.count} activities."
end
