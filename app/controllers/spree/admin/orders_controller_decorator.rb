##
# Overrides spree's Admin Order Controller
module Spree
  Admin::OrdersController.class_eval do
    ##
    # Manually generate FTP file for order
    def generate_ftp_file
      @order = Order.find_by_number(params[:id])

      if @order&.save_txt_file
        flash[:success] = "Generated FTP file for order"
      else
        flash[:error] = "Generating FTP file failed"
      end

      redirect_to edit_admin_order_path(@order)
    end

    ##
    # Collect order id's from params and send to shipping method
    # on {Spree::Order}.
    # @params (Array<String>)
    # @return nil
    def ship_orders
      unless params[:to_ship].present? && params[:to_ship].to_unsafe_h.any?
        flash[:error] = 'Please specify at least one item to ship'
        redirect_to admin_orders_path and return
      end

      Spree::Order.ship_items params[:to_ship].keys
      redirect_to admin_orders_path
    end
  end
end
