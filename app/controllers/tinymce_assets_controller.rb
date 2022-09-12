class TinymceAssetsController < ApplicationController
  skip_before_action :verify_authenticity_token, raise: false

  def create
    file = params[:file]
    # image = Image.save(params[:file])

    # image = ActiveStorage::Blob.create_before_direct_upload!(filename: params[:file])
    # image = Current.user.avatar.attach(params[:avatar])
    # Spree::Image.first.attachment.attach
    image = Spree::Image.new
    image.attachment.attach(file)
    image.save!
    # image = asset.attach(file)

    # render json: { location: view_context.image_url(image) }
    render json: { location: image.original_url }
  end
end
