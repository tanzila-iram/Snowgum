SITE_TITLE = 'Snowgum'
# This number is used to match stamina's invoicing system
ORDER_STARTING_NUMBER = 6000000
CONTACT_US_EMAIL = 'customer.service@snowgum.com.au'

CLIENT_DETAILS = {
  bsb: '063-154',
  account_number: '10777070',
  account_name: 'Inspire Apparel Pty Ltd (trading as Snowgum)',
  street: '27 Legacy Rd',
  suburb: 'Epping',
  state: 'VIC',
  postcode: '3076',
  email: 'customer.service@snowgum.com.au',
  phone: '03 8401 5907',
  website: 'https://www.snowgum.com.au',
  abn: '79 166 156 289',
  trading_name: 'Inspire Apparel Pty Ltd'
}

address = {
  address_line_1: "Snowgum, #{CLIENT_DETAILS[:street]}",
  address_line_2: "#{CLIENT_DETAILS[:suburb]} #{CLIENT_DETAILS[:state]} #{CLIENT_DETAILS[:postcode]}"
}

CLIENT_DETAILS.merge! address
