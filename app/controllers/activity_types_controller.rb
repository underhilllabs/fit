class ActivityTypesController < ApplicationController
  before_action :set_activity_type, only: %i[ edit update destroy ]

  def index
    @activity_types = Current.user.activity_types
  end

  def new
    @activity_type = Current.user.activity_types.new(color: "#2563eb")
  end

  def create
    @activity_type = Current.user.activity_types.new(activity_type_params)

    if @activity_type.save
      redirect_to activity_types_path, notice: "Activity type created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @activity_type.update(activity_type_params)
      redirect_to activity_types_path, notice: "Activity type updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @activity_type.destroy
    redirect_to activity_types_path, notice: "Activity type deleted."
  end

  private
    def set_activity_type
      @activity_type = Current.user.activity_types.find(params[:id])
    end

    def activity_type_params
      params.require(:activity_type).permit(:name, :color, :icon, :counts_toward_goal)
    end
end
