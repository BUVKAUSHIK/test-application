class SimulationsController < ApplicationController
  before_action :set_brand

  def create
    @simulation_job = @brand.simulation_jobs.create!(status: "pending")
    RunSimulationJob.perform_later(@simulation_job.id)
    redirect_to brand_simulation_path(@brand, @simulation_job), notice: "Simulation started."
  end

  def show
    @simulation_job = @brand.simulation_jobs.find(params[:id])
    @results = @simulation_job.simulation_results.includes(:persona, :topic)
  end

  private

  def set_brand
    @brand = Brand.find(params[:brand_id])
  end
end
