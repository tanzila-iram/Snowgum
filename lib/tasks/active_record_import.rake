require 'csv'
require 'benchmark'

namespace :import do
  desc 'imports data from csv to postgresql'

  task batch_record: :environment do
    EXCLUDED_MODELS = %w[Spree::MenuItem Spree::Menu Spree::OptionValue
      Spree::ReimbursementType::OriginalPayment Spree::ReimbursementType::Exchange
      Spree::ReturnsCalculator Spree::Calculator::Returns::DefaultRefundAmount]

    %w[lft rgt depth].each do |column|
      Spree::Taxon.module_eval <<-"end_eval", __FILE__, __LINE__
        def #{column}=(x)
          # do nothing
        end
      end_eval
    end

    DataSource.establish_connection(adapter: 'postgresql', encoding: 'unicode',
      database: 'snowgum-dev', host: 'localhost', user: 'postgres', password: 'password', pool: 5)

    models = ActiveRecord::Base.descendants.
      select{ |d| d.table_exists? }.
      reject!{ |d|  EXCLUDED_MODELS.include?(d.name) }

    models.each do |model|
      puts "Importing #{model}..."

      records = []
      table = model.table_name

      DataSource.set_table(table)
      DataSource.limit(10).each { |row| records << row.attributes }

      new_records = records.map do |attrs|
        DataSource.cleanup_attributes(attrs)

        model.new(attrs)
      end

      ActiveRecord::Base.transaction do
        model.unscoped.delete_all
        model.import(new_records, validate: false)

        puts ">> Imported #{model}\n\n"
      end
    end
  end
end

class DataSource < ActiveRecord::Base
  # Taken from: https://github.com/spree/spree/blob/c709c63c2e8909b4e73a6f60bd15e9e4ac404a0f/core/app/models/spree/image.rb
  # Without this we get issues trying to store data in the "assets.type" column
  self.inheritance_column = nil

  def self.set_table(table)
    case table
    when 'spree_cms_pages'
      mapped_table = 'spree_pages'
    else
      mapped_table = table
    end

    self.table_name = mapped_table

    puts "Mapped table: #{table} to #{mapped_table}"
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
    end

    if table_name == 'spree_products'
      attrs.transform_keys!({ "is_gift_card" => "gift_card" })
    end

    if table_name == 'spree_calculators'
      attrs["preferences"] = YAML.load(attrs["preferences"]) unless attrs["preferences"].nil?
    end
  end
end
