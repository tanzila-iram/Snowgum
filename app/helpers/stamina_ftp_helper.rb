# Common Stamina FTP login and file/path options
module StaminaFtpHelper
  require 'net/ftp'

  ##
  # Setup FTP options including connection credentials and paths for local and FTP server handling.
  # @param filename (String)
  # @return (Hash)
  def ftp_options(filename)
    # Setup strings to paths/files
    local_orders_path = 'tmp/orders/'
    updates_path = '/mvi_updates/'
    tmp_orders_updates = local_orders_path + updates_path
    local_file_path = tmp_orders_updates + filename
    ftp_file_path = updates_path + filename

    # Create temp directories if needed
    FileUtils.mkdir_p(tmp_orders_updates)
    FileUtils.mkdir_p(tmp_orders_updates + '/fail')
    FileUtils.mkdir_p(tmp_orders_updates + '/success')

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
