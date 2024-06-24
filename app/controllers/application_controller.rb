class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  ##
  # Adds relevant details into the payload for lograge output in greylog
  # @return [Hash]
  def append_info_to_payload(payload)
    return unless Rails.env.production?

    super

    payload[:current_order] = spree_current_order&.number if respond_to?(:spree_current_order)
    payload[:current_user] = try_spree_current_user&.to_log_string if respond_to?(:try_spree_current_user)
    payload[:filtered_parameters] = request.filtered_parameters if request.filtered_parameters.present?
    payload[:referer] = request.referer if request.referer.present?
    payload[:user_agent] = request.user_agent if request.user_agent.present?
    payload[:user_ip] = request.remote_ip if request.remote_ip.present?
  end
end
