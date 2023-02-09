# Sends email notifications about the results of processing a customer shipping file.
class OrderUpdateMailer < ActionMailer::Base
  default reply_to: 'noreply@snowgum.com.au'
  default from: CONTACT_US_EMAIL

  ##
  # Sends an email with an attached text file containing information about processing failures.
  # @param text_file path to order failure text fie
  # @param errors (Array) array of error messages from processing
  def process_fail(text_file, errors)
    @errors = errors

    attachments['exportOrdUpdate_fail.txt'] = File.read(text_file)

    mail to: CONTACT_US_EMAIL, subject: 'Customer shipping file process FAIL'
  end

  ##
  # Sends an email with an attached text file containing information about successful processing.
  # @param text_file path to the text file containing the shipping information.
  def process_success(text_file)
    attachments['exportOrdUpdate_success.txt'] = File.read(text_file)

    mail to: CONTACT_US_EMAIL, subject: 'Customer shipping file process SUCCESS'
  end
end
