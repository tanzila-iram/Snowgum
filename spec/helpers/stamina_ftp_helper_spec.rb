require 'rails_helper'

describe StaminaFtpHelper do
  it 'returns a Hash of FTP options' do
    ENV['FTP_IP'] = 'test.com'
    ENV['FTP_USER'] = 'test'
    ENV['FTP_PASSWORD'] = 'test'
    file_name = 'test.txt'

    expect(helper.ftp_options(file_name)).to eq({ ftp_file_path: '/mvi_updates/test.txt',
      host: 'test.com', local_file_path: 'tmp/orders//mvi_updates/test.txt',
      local_orders_path: 'tmp/orders/', password: 'test', updates_path: '/mvi_updates/',
      username: 'test' })
  end
end
