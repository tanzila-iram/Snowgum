require 'rails_helper'

describe OrderUpdateMailer do
  include EmailSpec::Helpers
  include EmailSpec::Matchers

  describe '#process_fail' do
    before do
      export_file_path = "#{(Rails.root + 'spec/fixtures/files/')}mvi_updates/failedExportOrdUpdate.txt"

      @email = OrderUpdateMailer.process_fail(export_file_path, [1])
    end

    it 'should have the correct from address' do
      expect(@email).to deliver_from('customer.service@snowgum.com.au')
    end

    it 'should have the correct attachment' do
      set_current_email(@email)
      expect(current_email_attachments[0].filename).to eq('exportOrdUpdate_fail.txt')
    end

    it 'should have the correct to address' do
      expect(@email).to deliver_to('customer.service@snowgum.com.au')
    end

    it 'should have the correct subject' do
      expect(@email).to have_subject('Customer shipping file process FAIL')
    end
  end

  describe '#process_success' do
    before do
      export_file_path = "#{(Rails.root + 'spec/fixtures/files/')}mvi_updates/successfulExportOrdUpdate.txt"

      @email = OrderUpdateMailer.process_success(export_file_path)
    end

    it 'should have the correct from address' do
      expect(@email).to deliver_from('customer.service@snowgum.com.au')
    end

    it 'should have the correct attachment' do
      set_current_email(@email)
      expect(current_email_attachments[0].filename).to eq('exportOrdUpdate_success.txt')
    end

    it 'should have the correct to address' do
      expect(@email).to deliver_to('customer.service@snowgum.com.au')
    end

    it 'should have the correct subject' do
      expect(@email).to have_subject('Customer shipping file process SUCCESS')
    end
  end
end
