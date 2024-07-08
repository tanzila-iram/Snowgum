module Spree
  class OrderMailer < BaseMailer
    default from: "#{CONTACT_US_EMAIL}"

    ##
    # Sends a confirmation email to the customer for a specific order.
    #
    # @param order [Spree::Order, Integer] The order object or its ID
    # @param resend [Boolean] Whether this is a resend of a previous confirmation email
    # @return [Mail::Message] The email message object
    def confirm_email(order, resend = false)
      @order = order.is_a?(Spree::Order) ? order : Spree::Order.find(order)
      attachments["#{@order.number}_#{@order.user.try(:is_wholesaler?) ? "order.pdf": "invoice.pdf"}"] = order_pdf(@order)
      subject = (resend ? "[#{Spree.t(:resend).upcase}] " : '')
      subject += "#{Spree::Store.current.name} #{Spree.t('order_mailer.confirm_email.subject')} ##{@order.number}"

      mail(to: @order.email, subject: subject)
    end

    ##
    # Sends a cancellation email to the customer for a specific order.
    #
    # @param order [Spree::Order, Integer] The order object or its ID
    # @param resend [Boolean] Whether this is a resend of a previous cancellation email
    # @return [Mail::Message] The email message object
    def cancel_email(order, resend = false)
      @order = order.is_a?(Spree::Order) ? order : Spree::Order.find(order)
      subject = (resend ? "[#{Spree.t(:resend).upcase}] " : '')
      subject += "Snowgum - Cancellation of Order ##{@order.number}"

      mail(to: @order.email, subject: subject)
    end

    ##
    # Sends a notification email to the store owner about a new guest checkout order.
    #
    # @param order [Spree::Order, Integer] The order object or its ID
    # @return [Mail::Message] The email message object
    def store_owner_notification_email(order)
      @order = order.respond_to?(:id) ? order : Spree::Order.find(order)
      current_store = @order.store
      subject = Spree.t('order_mailer.store_owner_notification_email.subject', store_name: current_store.name)

      mail(to: current_store.new_order_notifications_email, subject: subject)
    end

    private
      ##
      # Generates a PDF document for a given order by using FOP to generate the PDF. It first renders an FO XML
      # representation of the order, then converts this to PDF.
      #
      # @param order [Spree::Order] The order object for which to generate the PDF
      # @return [String] The binary string containing the generated PDF
      def order_pdf(order)
        controller = Spree::OrdersController.new
        controller.instance_variable_set(:@order, order)
        fo = controller.render_to_string(action: 'show', layout: false, fo: nil, formats: [:fo])
        FopRemote.xml_to_pdf(fo)
      end
  end
end
