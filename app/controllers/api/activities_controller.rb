class Api::ActivitiesController < Api::BaseController
  def index
    user = Current.user
    week = Date.iso8601(params[:date].to_s).all_week(:sunday)
    render json: {
      goal: user.weekly_minutes_goal,
      minimum: user.weekly_minutes_minimum,
      types: user.activity_types.as_json(only: %i[ id name color icon counts_toward_goal ]),
      activities: user.activities.performed_between(week).recent_first.as_json(
        only: %i[ id activity_type_id performed_on duration_minutes distance distance_unit notes ]
      )
    }
  rescue Date::Error
    render json: { error: "Invalid date" }, status: :bad_request
  end

  def create
    save Current.user.activities.new
  end

  def update
    save Current.user.activities.find(params[:id])
  end

  def destroy
    Current.user.activities.find(params[:id]).destroy!
    head :no_content
  end

  private
    def save(activity)
      attributes = params.require(:activity).permit(
        :activity_type_id, :performed_on, :duration_minutes, :distance, :distance_unit, :notes
      )
      if activity.update(attributes)
        head :no_content
      else
        render json: { error: activity.errors.full_messages.to_sentence }, status: :unprocessable_content
      end
    end
end
