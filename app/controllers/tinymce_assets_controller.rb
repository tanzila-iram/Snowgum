class TinymceAssetsController < ApplicationController
  skip_before_action :verify_authenticity_token, raise: false

  def create
    file = params[:file]
    image = Spree::Image.new
    image.attachment.attach(file)
    image.save!

    render json: { location: url_for(image.attachment) }
  end
end
