class BrandsController < ApplicationController
  def new
    @brand = Brand.new
  end

  def create
    @brand = Brand.new(brand_params)

    ActiveRecord::Base.transaction do
      if @brand.save
        brand_url = @brand.brand_urls.create!(
          address: @brand.url,
          url_type: "homepage",
          is_primary: true,
          crawl_status: "pending"
        )
        CrawlJob.perform_later(brand_url.id)
        redirect_to @brand, notice: "Brand created. Site audit in progress..."
      else
        render :new, status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    @brand.errors.add(:base, e.message)
    render :new, status: :unprocessable_entity
  end

  def show
    @brand = Brand.find(params[:id])
    @recommendations = @brand.recommendations.by_priority
    @simulation_job = @brand.latest_simulation_job
    @brand_url = BrandUrl.new
  end

  private

  def brand_params
    params.require(:brand).permit(:name, :url)
  end
end
