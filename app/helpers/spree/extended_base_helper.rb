module Spree
  module ExtendedBaseHelper
    include Spree::BaseHelper

    # Human readable list of variant options
    def variant_options(v)
      v.options_text
    end
  end
end
