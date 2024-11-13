# Controller to handle file uploads from the TinyMCE editor.
# It supports both PDFs and image files, allowing them to be uploaded as assets and returning the file URL upon
# successful upload.
class TinymceAssetsController < ApplicationController
  skip_before_action :verify_authenticity_token, raise: false


  ##
  # This action handles file uploads from TinyMCE.
  #
  # @param [File] - The uploaded file object, typically an image or PDF.
  # @return [JSON]
  def create
    file = params[:file]
    asset = file.content_type == 'application/pdf' ? Spree::Pdf.new : Spree::Image.new

    asset.attachment.attach(file)

    if asset.save
      render json: { location: url_for(asset.attachment), title: file.original_filename }
    else
      render json: { error: asset.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
