class OrderDecorator < Draper::Decorator
  def address_lines
    "#{object.shipping_address.address1}, #{object.shipping_address.address2}"
  end

  def billing_name
    "#{object.billing_address.firstname} #{object.billing_address.lastname}"
  end

  def shipping_name
    "#{object.shipping_address.firstname} #{object.shipping_address.lastname}"
  end

  def shipping_state_country
    "#{object.shipping_address.state.abbr} #{object.shipping_address.country.name}"
  end

  def billing_state_country
    "#{object.billing_address.state.abbr} #{object.billing_address.country.name}"
  end

  def invoice_name
    "#{object.ship_address.last_name}, #{object.ship_address.first_name}"
  end
end
