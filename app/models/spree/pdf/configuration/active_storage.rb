##
# Provides ActiveStorage configuration and validation for PDF attachments
module Spree
  class Pdf < Asset
    module Configuration
      module ActiveStorage
        extend ActiveSupport::Concern

        included do
          has_one_attached :attachment

          validates :attachment, attached: true, content_type: 'application/pdf'
        end
      end
    end
  end
end
