class BrandUrlsController < ApplicationController
  before_action :set_brand
  before_action :set_brand_url, only: [:destroy, :recrawl]

  def create
    @brand_url = @brand.brand_urls.build(brand_url_params)

    if @brand_url.save
      enqueue_crawl(@brand_url) if @brand_url.crawlable?
      respond_to do |format|
        format.html { redirect_to @brand, notice: "URL added." }
        format.turbo_stream { render_url_updates(notice: "URL added.") }
      end
    else
      respond_to do |format|
        format.html { redirect_to @brand, alert: @brand_url.errors.full_messages.to_sentence }
        format.turbo_stream { render_url_updates(alert: @brand_url.errors.full_messages.to_sentence) }
      end
    end
  end

  def destroy
    if @brand_url.is_primary?
      redirect_to @brand, alert: "Cannot delete the primary URL. Promote another web URL first."
      return
    end

    if @brand.brand_urls.web_urls.count <= 1 && @brand_url.web_url?
      redirect_to @brand, alert: "Cannot delete the last web URL for this brand."
      return
    end

    @brand_url.destroy!

    respond_to do |format|
      format.html { redirect_to @brand, notice: "URL removed. Audit history preserved." }
      format.turbo_stream { render_url_updates(notice: "URL removed. Audit history preserved.") }
    end
  end

  def recrawl
    unless @brand_url.crawlable?
      redirect_to @brand, alert: "Alternate URLs are not crawled."
      return
    end

    if @brand_url.crawl_status == "crawling"
      redirect_to @brand, alert: "Crawl already in progress for this URL."
      return
    end

    @brand_url.update!(crawl_status: "pending", last_error: nil)
    enqueue_crawl(@brand_url)

    respond_to do |format|
      format.html { redirect_to @brand, notice: "Re-crawl started." }
      format.turbo_stream { render_url_updates(notice: "Re-crawl started.") }
    end
  end

  private

  def set_brand
    @brand = Brand.find(params[:brand_id])
  end

  def set_brand_url
    @brand_url = @brand.brand_urls.find(params[:id])
  end

  def brand_url_params
    params.require(:brand_url).permit(:address, :label, :url_type)
  end

  def enqueue_crawl(brand_url)
    CrawlJob.perform_later(brand_url.id)
  end

  def render_url_updates(notice: nil, alert: nil)
    flash.now[:notice] = notice if notice
    flash.now[:alert] = alert if alert

    render turbo_stream: [
      turbo_stream.replace("url_list", partial: "brand_urls/list", locals: { brand: @brand }),
      turbo_stream.replace("audit_history", partial: "brand_urls/audit_history", locals: { brand: @brand }),
      turbo_stream.replace("url_form", partial: "brand_urls/form", locals: { brand: @brand, brand_url: BrandUrl.new })
    ]
  end
end
