class ActivityType < ApplicationRecord
  HEX_COLOR = /\A#(?:\h{3}|\h{6})\z/

  belongs_to :user
  has_many :activities, dependent: :destroy

  normalizes :color, with: ->(c) { c.strip.downcase }

  validates :name, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }
  validates :color, presence: true, format: { with: HEX_COLOR, message: "must be a hex color like #2563eb" }

  # Default palette seeded for every new user. See User#seed_default_activity_types.
  DEFAULTS = [
    { name: "Weight Lifting", color: "#7c3aed", icon: "🏋️" },
    { name: "Running",        color: "#ef4444", icon: "🏃" },
    { name: "Cycling",        color: "#f59e0b", icon: "🚴" },
    { name: "Swimming",       color: "#0ea5e9", icon: "🏊" },
    { name: "Walking",        color: "#22c55e", icon: "🚶" }
  ].freeze

  default_scope { order(:name) }
end
