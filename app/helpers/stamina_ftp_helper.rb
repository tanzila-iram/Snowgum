# Common Stamina FTP login and file/path options
module StaminaFtpHelper
  require 'net/ftp'

  def ftp_options(filename)
    local_orders_path = ENV['ORDER_FTP_PATH'] || 'tmp/orders/'
    updates_path = '/mvi_updates/'
    local_file_path = local_orders_path + updates_path + filename
    ftp_file_path = updates_path + filename

    {
      host: ENV['FTP_IP'],
      username: ENV['FTP_USER'],
      password: ENV['FTP_PASSWORD'],
      ftp_file_path: ftp_file_path,
      local_file_path: local_file_path,
      local_orders_path: local_orders_path,
      updates_path: updates_path
    }
  end
end
