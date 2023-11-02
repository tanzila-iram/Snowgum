require 'benchmark'

namespace :import do
  desc 'imports data from connected source DB to destination DB (current DB defined in database.yml)'

  task :batch_record, [:model] => :environment do |task, args|
    # Invoke gem models so they are included when we call #descendants.
    # There may be a better way to do this but I could not find it :/
    MviDeployment::Update rescue nil
    Spree::Comment
    Spree::Country
    Spree::CustomerReturn
    Spree::GiftCardTransaction
    Spree::GiftCard
    Spree::LogEntry
    Spree::OauthAccessToken
    Spree::OptionTypePrototype
    Spree::OptionValueVariant
    Spree::OrderPromotion
    Spree::ProductOptionType
    Spree::ProductPromotionRule
    Spree::ProductsTaxon
    Spree::PromotionActionLineItem
    Spree::PromotionCategory
    Spree::PromotionRuleTaxon
    Spree::PromotionRuleUser
    Spree::RefundReason
    Spree::RelationType
    Spree::Relation
    Spree::ReturnAuthorizationReason
    Spree::RoleUser
    Spree::ShippingMethodCategory
    Spree::ShippingMethodZone
    Spree::SlideLocation
    Spree::SlideSlideLocation
    Spree::Slide
    Spree::State
    Spree::StateChange
    Spree::StoreCreditEvent
    Spree::StoreCreditType
    Spree::Tracker
    Spree::ZoneMember

    # Exclude models with no table or empty table in old spree - therefore nothing to migrate.
    # Also exclude models with no table in new spree, such as STI models.
    EXCLUDED_MODELS = %w[
      Spree::Calculator::DefaultTax
      Spree::Calculator::FlatPercentItemTotal
      Spree::Calculator::FlatRate
      Spree::Calculator::FlexiRate
      Spree::Calculator::GiftCardCalculator
      Spree::Calculator::PercentOnLineItem
      Spree::Calculator::RelatedProductDiscount
      Spree::Calculator::Returns::DefaultRefundAmount
      Spree::Calculator::Shipping::DigitalDelivery
      Spree::Calculator::Shipping::FlatPercentItemTotal
      Spree::Calculator::Shipping::FlatRate
      Spree::Calculator::Shipping::FlexiRate
      Spree::Calculator::Shipping::PerItem
      Spree::Calculator::Shipping::PriceSack
      Spree::Calculator::TieredPercent
      Spree::Calculator::TieredFlatRate
      Spree::ReturnsCalculator
      Spree::Gateway::AuthorizeNet
      Spree::Gateway::AuthorizeNetCim
      Spree::Gateway::BalancedGateway
      Spree::Gateway::Banwire
      Spree::Gateway::Beanstream
      Spree::Gateway::Bogus
      Spree::Gateway::BogusSimple
      Spree::Gateway::BraintreeGateway
      Spree::Gateway::CardSave
      Spree::Gateway::CyberSource
      Spree::Gateway::DataCash
      Spree::Gateway::Epay
      Spree::Gateway::Eway
      Spree::Gateway::EwayRapid
      Spree::Gateway::Maxipago
      Spree::Gateway::Migs
      Spree::Gateway::Moneris
      Spree::Gateway::PayJunction
      Spree::Gateway::PayPalGateway
      Spree::Gateway::PayflowPro
      Spree::Gateway::Paymill
      Spree::Gateway::PinGateway
      Spree::Gateway::Quickpay
      Spree::Gateway::SagePay
      Spree::Gateway::SecurePayAU
      Spree::Gateway::SpreedlyCoreGateway
      Spree::Gateway::StripeGateway
      Spree::Gateway::StripeElementsGateway
      Spree::Gateway::StripeApplePayGateway
      Spree::Gateway::StripeAchGateway
      Spree::Gateway::UsaEpayTransaction
      Spree::Gateway::Worldpay
      Spree::Menu
      Spree::MenuItem
      Spree::PaymentMethod::Check
      Spree::PaymentMethod::GiftCard
      Spree::PaymentMethod::StoreCredit
      Spree::Promotion::Actions::CreateAdjustment
      Spree::Promotion::Actions::CreateItemAdjustments
      Spree::Promotion::Actions::CreateLineItems
      Spree::Promotion::Actions::FreeShipping
      Spree::Promotion::Rules::Country
      Spree::Promotion::Rules::FirstOrder
      Spree::Promotion::Rules::ItemTotal
      Spree::Promotion::Rules::OneUsePerUser
      Spree::Promotion::Rules::OptionValue
      Spree::Promotion::Rules::Product
      Spree::Promotion::Rules::Taxon
      Spree::Promotion::Rules::User
      Spree::Promotion::Rules::UserLoggedIn
      Spree::ReimbursementType::Exchange
      Spree::ShippingCalculator
      Spree::Store
      Spree::Wishlist
      Spree::WishedItem
      Spree::OauthAccessToken
    ]

    count = 0
    skipped_models = []

    # Override taxon column handling since Spree has it's own definition to prevent writing to these
    %w[lft rgt depth].each do |column|
      Spree::Taxon.module_eval <<-"end_eval", __FILE__, __LINE__
        def #{column}=(x)
          self[:#{column}] = x
        end
      end_eval
    end

    # Override order address column handling since Spree has it's own definition to write to these.
    # It tried to find the address first, which we may not have imported yet.
    # Spree Core code: models/spree/order/address_book.rb
    Spree::Order::AddressBook.module_eval <<-"end_eval", __FILE__, __LINE__
      def bill_address_id=(x)
        self[:bill_address_id] = x
      end

      def ship_address_id=(x)
        self[:ship_address_id] = x
      end
    end_eval

    # Source DB connection
    DataSource.establish_connection(adapter: 'postgresql', encoding: 'unicode',
      database: 'snowgum-old_prod', host: 'localhost', user: 'postgres', password: 'password', pool: 10)

    if args[:model]
      models = [args[:model].constantize]
    else
      models = [Spree::Store] #Ensure Spree::Store is first
      models += ActiveRecord::Base.descendants.
        select{ |d| d.table_exists? }.
        reject!{ |d| EXCLUDED_MODELS.include?(d.name) }
    end

    time = Benchmark.realtime do
      models.each do |model|
        puts "#{model}"

        begin
          model_count = 0
          source_count = 0

          DataSource.set_table(model)

          ActiveRecord::Base.transaction do
            puts "Deleting current records for: #{model}..."
            model.unscoped.delete_all

            DataSource.in_batches do |batch|
              records = batch.map(&:attributes)

              puts 'Cleaning up attributes'

              new_records = records.map do |attrs|
                DataSource.cleanup_attributes(attrs)

                model.inheritance_column = nil
                model.new(attrs)
              end

              puts 'Importing...'

              model.import(new_records, validate: false)

              source_count = DataSource.unscoped.count
              model_count = model.unscoped.count

              puts ">> Imported #{model_count}/#{source_count} rows for #{model}"
            end

            puts "### Count mismatch" if model_count != source_count
          end
        rescue StandardError => e
          skipped_models << model.to_s
          puts "\n!!! Skipped #{model} because: #{e}"
        end

        puts "\n\n\n"
        count += 1
      end

      unless args[:model]
        # Final cleanup
        puts "Cleaning up..."
        Spree::OauthAccessToken.delete_all
        store = Spree::Store.first

        puts "Populating linking tables..."

        Spree::ProductsStore.delete_all
        product_stores = Spree::Product.unscoped.map do |p|
          time = Time.zone.now
          { product_id: p.id, store_id: store.id, created_at: time, updated_at: time }
        end
        Spree::ProductsStore.insert_all(product_stores)

        Spree::StorePaymentMethod.delete_all
        Spree::PaymentMethod.inheritance_column = nil
        payment_method_stores = Spree::PaymentMethod.unscoped.map do |p|
          { payment_method_id: p.id, store_id: store.id }
        end
        Spree::StorePaymentMethod.insert_all(payment_method_stores)

        Spree::StorePromotion.delete_all
        promotion_stores = Spree::Promotion.unscoped.map do |p|
          time = Time.zone.now
          { promotion_id: p.id, store_id: store.id, created_at: time, updated_at: time }
        end
        Spree::StorePromotion.insert_all(promotion_stores)


        puts "Updating RTE binary references..."

        ActiveRecord::Base.connection.execute(
          <<-SQL
            -- Make relative absolute
            UPDATE spree_products
            SET description = REPLACE(description, '="/ckeditor_assets/', '="https://admin.snowgum.com.au/ckeditor_assets/');

            UPDATE spree_cms_pages
            SET content = REPLACE(content, '="/ckeditor_assets/', '="https://admin.snowgum.com.au/ckeditor_assets/');


            -- Point absolute to new URL
            UPDATE spree_products
            SET description = REPLACE(description, '="https://www.snowgum.com.au/ckeditor_assets/', '="https://admin.snowgum.com.au/ckeditor_assets/');

            UPDATE spree_cms_pages
            SET content = REPLACE(content, '="https://www.snowgum.com.au/ckeditor_assets/', '="https://admin.snowgum.com.au/ckeditor_assets/');
          SQL
        )


        puts "Resetting PG Sequences..."

        tables = ActiveRecord::Base.connection.tables - %w(schema_migrations spree_payment_methods_stores ar_internal_metadata)
        tables.each do |table_name|
          ActiveRecord::Base.connection.execute(
            <<-SQL
              BEGIN;
              -- protect against concurrent inserts while you update the counter
              LOCK TABLE #{table_name} IN EXCLUSIVE MODE;
              -- Update the sequence
              SELECT setval('#{table_name}_id_seq', COALESCE((SELECT MAX(id)+1 FROM #{table_name}), 1), false);
              COMMIT;
            SQL
          )
        end
      end
    end

    puts "\n\nTotal tables imported: #{count}"
    puts "\n\nTotal models skipped: #{skipped_models.size}"
    puts "\nSkipped models:\n#{skipped_models.join("\n")}"
    puts "\n\nTotal time: #{time.seconds.in_minutes.round} minutes"
  end
end

class DataSource < ActiveRecord::Base
  # Taken from: https://github.com/spree/spree/blob/c709c63c2e8909b4e73a6f60bd15e9e4ac404a0f/core/app/models/spree/image.rb
  # Without this we get issues trying to store data in the "assets.type" column
  self.inheritance_column = nil

  def self.set_table(model)
    model_name = model.to_s
    table = model.table_name
    mapped_table = table
    mapped_table = 'spree_pages' if table == 'spree_cms_pages'
    mapped_table = 'spree_gateways' if model_name == 'Spree::Gateway'

    self.table_name = mapped_table

    puts "Mapped: #{model_name}/#{table} to #{mapped_table}"
  end

  def self.cleanup_attributes(attrs)
    if table_name == 'spree_pages'
      attrs.transform_keys!({ "body" => "content" })
      attrs.delete("show_in_header")
      attrs.delete("foreign_link")
      attrs.delete("position")
      attrs.delete("meta_keywords")
      attrs.delete("layout")
      attrs.delete("show_in_sidebar")
      attrs.delete("render_layout_as_partial")
      attrs.delete("show_in_footer")
      attrs["type"] = 'Spree::Cms::Pages::StandardPage'
      attrs["locale"] = 'en'
      attrs["store_id"] = Spree::Store.first.id
    elsif (%w[spree_store_credits spree_taxonomies]).include?(table_name)
      attrs["store_id"] = Spree::Store.first.id
    end

    attrs["preferences"] = YAML.load(attrs["preferences"]) unless attrs["preferences"].nil?
  end
end

class Spree::ProductsTaxon < ActiveRecord::Base
  self.table_name = 'spree_products_taxons'
end

class Spree::SlideSlideLocation < ActiveRecord::Base
  self.table_name = 'spree_slide_slide_locations'
end

class Spree::Tracker < ActiveRecord::Base
  self.table_name = 'spree_trackers'
end

class Spree::ProductsStore < ActiveRecord::Base
  self.table_name = 'spree_products_stores'
end
