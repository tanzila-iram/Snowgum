module Spree
  class OrderMailer < BaseMailer

    default from: "#{CONTACT_US_EMAIL}"

    def confirm_email(order, resend = false)
      @order = order.is_a?(Spree::Order) ? order : Spree::Order.find(order)
      attachments["#{@order.number}_#{@order.user.try(:is_wholesaler?) ? "order.pdf": "invoice.pdf"}"] = order_pdf(@order)
      subject = (resend ? "[#{Spree.t(:resend).upcase}] " : '')
      subject += "#{Spree::Store.current.name} #{Spree.t('order_mailer.confirm_email.subject')} ##{@order.number}"
      mail(to: @order.email, subject: subject)
    end

    def cancel_email(order, resend = false)
      @order = order.is_a?(Spree::Order) ? order : Spree::Order.find(order)
      subject = (resend ? "[#{Spree.t(:resend).upcase}] " : '')
      subject += "Snowgum - Cancellation of Order ##{@order.number}"
      mail(to: @order.email, subject: subject)
    end

    private
      def order_pdf(order)
        controller = Spree::Admin::OrdersController.new
        controller.instance_variable_set(:@order, order)
        fo = controller.render_to_string(action: 'show', layout: false, fo: nil, formats: [:fo])
        FopRemote.xml_to_pdf(fo)
      end
  end
end
