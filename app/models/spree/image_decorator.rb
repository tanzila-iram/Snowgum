##
# Extend Spree's Image class to include s3_url
module Spree
  Image.class_eval do
    def styles
      self.class.styles.map do |_, size|
        width, height = size.chop.split('x')

        {
          url: generate_url(size: size),
          s3_url: s3_generate_url(size: size) || '',
          size: size,
          width: width,
          height: height
        }
      end
    end

    private

    def s3_generate_url(size:, gravity: 'center', quality: 80, background: 'show')
      return if size.blank?

      size = size.gsub(/\s+/, '')

      return unless size.match(/(\d+)x(\d+)/)

      variant = attachment.variant(gravity: gravity, resize: size, extent: size,
        background: background, quality: quality.to_i)

      variant.service_url
    end
  end
end
