class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :activity_types, dependent: :destroy
  has_many :activities, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :weekly_minutes_goal, :weekly_minutes_minimum,
    numericality: { only_integer: true, greater_than: 0 }
  validate :minimum_below_goal

  after_create :seed_default_activity_types

  private
    # Give every new account a configurable, color-coded starter palette.
    def seed_default_activity_types
      ActivityType::DEFAULTS.each { |attrs| activity_types.create!(attrs) }
    end

    def minimum_below_goal
      return if weekly_minutes_minimum.blank? || weekly_minutes_goal.blank?
      errors.add(:weekly_minutes_minimum, "must be less than the weekly goal") if weekly_minutes_minimum >= weekly_minutes_goal
    end
end
