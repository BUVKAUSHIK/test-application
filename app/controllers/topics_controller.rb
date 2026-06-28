class TopicsController < ApplicationController
  before_action :set_brand

  def new
    @topic = @brand.topics.build
  end

  def create
    @topic = @brand.topics.build(topic_params)

    if @topic.save
      redirect_to @brand, notice: "Topic added successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_brand
    @brand = Brand.find(params[:brand_id])
  end

  def topic_params
    params.require(:topic).permit(:name)
  end
end
