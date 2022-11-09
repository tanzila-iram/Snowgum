# API Controller to handle creating and adding gift card to orders.
# TODO: the comments here are intentional as this is a work in progress. They will either need to be removed or reinstated in the near future
module Spree
  module Api
    module V2
      module Storefront
        class GiftCardsController < ::Spree::Api::V2::Storefront::CartController
          before_action :load_variant, only: :create
          # before_action :load_gift_card, only: :redeem
          #
          # def redeem
          #   if @gift_card.safely_redeem(spree_current_user)
          #     redirect_to redirect_after_redeem, flash: { success: Spree.t(:gift_card_redeemed) }
          #   else
          #     redirect_to root_path, flash: { error: @gift_card.errors.full_messages.to_sentence }
          #   end
          # end
          #
          # def new
          #   find_gift_card_variants
          #   @gift_card = GiftCard.new
          # end

          # Create gift card and add as line item to current order.
          def create
            spree_authorize! :create, Spree::Order
            spree_authorize! :update, spree_current_order, order_token
            spree_authorize! :show, @variant

            # Wrap the transaction script in a transaction so it is an atomic operation
            Spree::GiftCard.transaction do
              @gift_card = GiftCard.new(gift_card_params)
              @gift_card.save!

              result = add_item_service.call(
                order: spree_current_order,
                variant: @variant,
                quantity: 1,
                options: { gift_card: @gift_card }
              )

              # Save gift card
              @gift_card.line_item = result.value
              @gift_card.save!

              render_order(result)
            end
          end

          private

          # def redirect_after_redeem
          #   root_path
          # end
          #
          # def load_gift_card
          #   @gift_card = Spree::GiftCard.where(code: params[:id]).last
          #   unless @gift_card
          #     redirect_to root_path, flash: { error: Spree.t(:gift_code_not_found) }
          #   end
          # end
          #
          # def find_gift_card_variants
          #   gift_card_product_ids = Product.not_deleted.where(is_gift_card: true).pluck(:id)
          #   @gift_card_variants = Variant.joins(:prices).where(["amount > 0 AND product_id IN (?) AND currency = (?)", gift_card_product_ids, Spree::Config.currency]).order("amount")
          # end

          def gift_card_params
            params.permit(:email, :name, :note, :variant_id)
          end

          def load_variant
            @variant = Spree::Variant.find_by(id: params[:variant_id])
          end
        end
      end
    end
  end
end
