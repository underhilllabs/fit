class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :activity_types, dependent: :destroy
  has_many :activities, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  after_create :seed_default_activity_types

  private
    # Give every new account a configurable, color-coded starter palette.
    def seed_default_activity_types
      ActivityType::DEFAULTS.each { |attrs| activity_types.create!(attrs) }
    end
end
