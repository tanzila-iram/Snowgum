require 'spec_helper'

RSpec.describe Spree::Image, type: :model do
  before do
    @image = create(:image)
  end

  describe '#styles' do
    it 'returns an Array' do
      expect(@image.styles).to be_a(Array)
    end

    it 'has correct hash keys' do
      hash = @image.styles[0]

      expect(hash).to include(:url, :s3_url, :size, :width, :height)
    end
  end

  describe '#s3_generate_url' do
    it 'returns nil if no size' do
      expect(@image.send(:s3_generate_url, size: nil)).to be_nil
    end

    it 'returns nil if size does not match format' do
      expect(@image.send(:s3_generate_url, size: '123')).to be_nil
    end

    it 'calls service_url' do
      expect_any_instance_of(ActiveStorage::VariantWithRecord).to receive(:service_url)

      @image.send(:s3_generate_url, size: '48x48>')
    end
  end
end
