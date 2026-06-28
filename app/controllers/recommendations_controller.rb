class RecommendationsController < ApplicationController
  before_action :set_brand

  def index
    @recommendations = @brand.recommendations.by_priority
  end

  def update
    @recommendation = @brand.recommendations.find(params[:id])

    if @recommendation.update(recommendation_params)
      redirect_to @brand, notice: "Recommendation updated."
    else
      redirect_to @brand, alert: "Could not update recommendation."
    end
  end

  private

  def set_brand
    @brand = Brand.find(params[:brand_id])
  end

  def recommendation_params
    params.require(:recommendation).permit(:status)
  end
end
