module Spree
  Admin::GiftCardsController.class_eval do
    include ActiveSupport::NumberHelper

    def index
      mapped_values = Spree::GiftCard.order(:original_value).map do |gc|
        [number_to_currency(gc.original_value), gc.original_value]
      end
      @values = mapped_values.uniq

      @q = Spree::GiftCard.ransack(params[:q])
      @gift_cards = @q.result.order(created_at: :desc)

      if params[:q]
        @gift_cards = @q.result(email_matches: "%#{params[:q][:email_cont]}%") if params[:q][:email_cont].present?
        @gift_cards = @q.result(name_matches: "%#{params[:q][:name_cont]}%") if params[:q][:name_cont].present?
        @gift_cards = @q.result(note_matches: "%#{params[:q][:note_cont]}%") if params[:q][:note_cont].present?
        @gift_cards = @q.result(original_value_eq: params[:q][:original_value_eq]) if params[:q][:original_value_eq].present?
      end

      @gift_cards = @gift_cards.page(params[:page])
    end
  end
end
