require 'rails_helper'

RSpec.describe TinymceAssetsController, type: :request do
  describe 'POST #create' do
    before do
      @pdf_file = Rack::Test::UploadedFile.new(Rails.root.join('spec', 'fixtures', 'files', 'test.pdf'),
        'application/pdf')
      @image_file = Rack::Test::UploadedFile.new(Rails.root.join('spec', 'fixtures', 'files', 'thinking-cat.jpg'),
        'image/jpg')
    end

    context 'when a PDF file is uploaded' do
      it 'creates a Spree::Pdf asset' do
        expect {
          post '/tinymce_assets', params: { file: @pdf_file }
        }.to change(Spree::Pdf, :count).by(1)
      end

      it 'returns a successful JSON response' do
        post '/tinymce_assets', params: { file: @pdf_file }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)).to be_a(Hash)
      end
    end

    context 'when an image file is uploaded' do
      it 'creates a Spree::Image asset' do
        expect {
          post '/tinymce_assets', params: { file: @image_file }
        }.to change(Spree::Image, :count).by(1)
      end

      it 'returns a successful JSON response' do
        post '/tinymce_assets', params: { file: @image_file }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)).to be_a(Hash)
      end
    end

    it 'returns an error when file attachment fails' do
      allow_any_instance_of(Spree::Image).to receive(:save).and_return(false)

      post '/tinymce_assets', params: { file: @image_file }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
