##
# The Pdf class inherits from Asset and includes ActiveStorage configuration, allowing it to handle PDF file storage
# and management.
module Spree
  class Pdf < Asset
    include Configuration::ActiveStorage
  end
end
