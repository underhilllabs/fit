class Activity < ApplicationRecord
  DISTANCE_UNITS = %w[ km mi m yd ].freeze

  belongs_to :user
  belongs_to :activity_type

  validates :performed_on, presence: true
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :distance, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :distance_unit, inclusion: { in: DISTANCE_UNITS }

  # The configured activity_type must belong to the same user as the activity.
  validate :activity_type_belongs_to_user

  scope :performed_between, ->(range) { where(performed_on: range) }
  scope :recent_first, -> { order(performed_on: :desc, created_at: :desc) }

  def formatted_duration
    "#{duration_minutes} min" if duration_minutes.present?
  end

  def formatted_distance
    return if distance.blank?
    "#{distance.to_s.sub(/\.0+\z/, "")} #{distance_unit}"
  end

  private
    def activity_type_belongs_to_user
      return if activity_type.blank? || user_id.blank?
      errors.add(:activity_type, "is not one of your activity types") if activity_type.user_id != user_id
    end
end
