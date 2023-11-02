# Overriding /spree_auth_devise-4.4.2/app/mailers/spree/user_mailer.rb
module Spree
  class UserMailer < defined?(Spree::BaseMailer) ? Spree::BaseMailer : ActionMailer::Base
    def reset_password_instructions(user, token, *_args)
      current_store_id = _args.inject(:merge)[:current_store_id]
      @current_store = Spree::Store.find(current_store_id) || Spree::Store.current
      @locale = @current_store.has_attribute?(:default_locale) ? @current_store.default_locale : I18n.default_locale
      I18n.locale = @locale if @locale.present?
      @user = user

      # To use with VueJS frontend we are required to specify a different password reset path
      path = '/resetPassword'
      query_params = URI.encode_www_form({ token: token })
      @edit_password_reset_url = URI::HTTPS.build(host: @current_store.url, path: path,
        query: query_params).to_s

      mail to: user.email, from: @current_store.mail_from_address, subject: @current_store.name + ' ' + I18n.t(:subject, scope: [:devise, :mailer, :reset_password_instructions]), store_url: @current_store.url
    end

    def confirmation_instructions(user, token, _opts = {})
      current_store_id = _opts[:current_store_id]
      @current_store = Spree::Store.find(current_store_id) || Spree::Store.current
      @confirmation_url = spree.confirmation_url(confirmation_token: token, host: Spree::Store.current.url)
      @email = user.email

      mail to: user.email, from: @current_store.mail_from_address, subject: @current_store.name + ' ' + I18n.t(:subject, scope: [:devise, :mailer, :confirmation_instructions]), store_url: @current_store.url
    end
  end
end
