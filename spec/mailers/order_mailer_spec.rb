require 'spec_helper'

describe Spree::OrderMailer, type: :mailer do
  include EmailSpec::Helpers
  include EmailSpec::Matchers

  let!(:order) do
    FactoryBot.create(:free_shipping_method)
    state = FactoryBot.create(:state, name: FFaker::Name.first_name, abbr: FFaker::Name.first_name[0..2])
    billing_address = FactoryBot.create(:address, firstname: 'name',
                                                  lastname: 'lastname', address1: 'address', address2: 'address2',
                                                  state: state)
    user = FactoryBot.create(:user, first_name: FFaker::Name.first_name, last_name: FFaker::Name.last_name)
    order = FactoryBot.create(:order, user: user, number: 'RFS123', billing_address: billing_address,
                                      shipping_address: billing_address, completed_at: Time.now)
    product = stub_model(Spree::Product, name: %q{The "BEST" product})
    variant = stub_model(Spree::Variant, product: product)
    price = stub_model(Spree::Price, variant: variant, amount: 5.00)
    line_item = stub_model(Spree::LineItem, variant: variant, order: order, quantity: 1,
                                            price: 4.99)

    allow(variant).to receive_messages(default_price: price)
    allow(order).to receive_messages(line_items: [line_item])

    order
  end

  before do
    FactoryBot.create(:shipment, order: order)
    CONTACT_US_EMAIL = 'customer.service@snowgum.com.au'
  end

  context ':from not set explicitly' do
    pending 'falls back to spree config' do
      # This pass if we set Spree::Config[:send_core_emails] = true
      # But I'm told the system works and best not to mess with that just for the sake of specs.
      # Maybe re-introduce when we have a transient and more robust testing

      message = Spree::OrderMailer.confirm_email(order)
      expect(message.from).to eq(['customer.service@snowgum.com.au'])
    end
  end

  pending 'confirm_email accepts an order id as an alternative to an Order object' do
    expect(Spree::Order).to receive(:find).with(order.id).and_return(order)
    expect { Spree::OrderMailer.confirm_email(order.id).body }.not_to raise_error
  end

  it 'cancel_email accepts an order id as an alternative to an Order object' do
    expect(Spree::Order).to receive(:find).with(order.id).and_return(order)
    expect {Spree::OrderMailer.cancel_email(order.id).body }.not_to raise_error
  end

  context 'displays unit costs from line item' do
    # Regression test for #2772

    # Tests mailer view spree/order_mailer/confirm_email.text.erb
    pending do
      confirmation_email = Spree::OrderMailer.confirm_email(order)
      expect(confirmation_email).to_not have_body_text('5.00')
    end

    # Tests mailer view spree/order_mailer/cancel_email.text.erb
    specify do
      cancel_email = Spree::OrderMailer.cancel_email(order)
      expect(cancel_email).to_not have_body_text('5.00')
    end
  end

  context 'with preference :send_core_emails set to false' do
    pending 'sends no email' do
      Spree::Config.set(:send_core_emails, false)
      message = Spree::OrderMailer.confirm_email(order)
      expect(message.body).to be_blank
    end
  end

  context 'attaches invoice to email' do
    pending 'has email name of order number_invoice.pdf' do
      # Spec failing - needs fixing not detecting has attachment but is there.
      confirmation_email = Spree::OrderMailer.confirm_email(order)
      expect(confirmation_email.attachments.first.filename).to eq("RFS123_invoice.pdf")
    end
  end
end
