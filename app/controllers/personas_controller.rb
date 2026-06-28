class PersonasController < ApplicationController
  before_action :set_brand

  def new
    @persona = @brand.personas.build
  end

  def create
    @persona = @brand.personas.build(persona_params)

    if @persona.save
      redirect_to @brand, notice: "Persona added successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_brand
    @brand = Brand.find(params[:brand_id])
  end

  def persona_params
    params.require(:persona).permit(:name, :description, :age_range, :interests)
  end
end
