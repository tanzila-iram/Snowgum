# Snowgum Setup Instructions
Instructions for MVI developers to setup local Snowgum project.
These instructions cover backend only - frontend is a separate project that connects to a running backend server. 

## Local Installation

### Install required tools and dependencies

The following may or may not be required depending on what you already have on your machine and 
whether you are checking out an existing project or a new install.

1. HomeBrew - https://brew.sh/
2. Install required packages

      ```bash
      brew install gpg postgresql redis imagemagick
      createuser -P -d postgres
      ```

3. RVM - https://rvm.io/
4. NVM - https://github.com/nvm-sh/nvm
5. Ruby - `rvm install 3.0.2`
6. Node - `nvm install`
7. Yarn - `npm -g install yarn`


## Setup

### Setup instructions
`bundle install` to get all base gems installed

`rake db:create` Make the database

`rake db:migrate` Bring it up to date with database migrations. This should be constantly tested to
make sure no breaking occurs in making a database from scratch is effected by any changes.

`yarn install` to build the asset packages

### Migration 
#### Data migration

Note that this is specifically when migrating old date from Spree ~3.7 to the newer Spree 4.4 (early 2023).
At this point in time it has been run on transient data but will need to be run when upgrading Production
on release.

If migrating from old Snowgum prod, you will need a local backup of the DB or you can point 
`lib/tasks/active_record_import.rake` to prod DB.

`rake import:batch_record` This runs on the assumption you have the destination DB created from previous steps. 
It usually takes about half an hour to run. 

#### Image migration

`rake images:migrate` Assumes a folder structure of `public/spree/**` and uploads files based on `storage.yml` config settings.

Source files can be found in Google Drive `/Shared drives/_Clients Active/Snowgum/Assets Backup/public/spree`

## Knowledge base

For current Spree docs, refer here: https://dev-docs.spreecommerce.org/

### Customise admin views
Initial spree installation copied views into local app so can edit here as normal. This is Spree's 
new preferred method instead of using Deface.

### Model decorators
`models/**/*_decorator.rb` files are used to extend Spree model behaviour.

---

### API
As this is headless application all data is shared between front and backend via API. 
Spree API docs can be found here: https://api.spreecommerce.org/

Customising the endpoints is done by extending the serializers in the "serializers" folder.
Customising sorting can be done by overriding the model `Sort` class in the "sorters" folder.
Customising finding/querying can be done by overriding the model `Find` class in the "finders" folder.

An authorised API request is made up of two requests - 1 to authenticate the user and 1 to fulfil
the request. These mostly come from the front end but it helps to know the structure of the request
for debugging purposes. 

An example request to add a gift card to the cart.

    POST https://admin.snowgum-uat.oz.to/spree_oauth/token
    Content-Type: application/json
    
    { 
      "grant_type": "password", 
      "username": "testing@testpmail.com", 
      "password": "abc123" 
    }

    ###

    POST https://admin.snowgum-uat.oz.to/api/v2/storefront/gift_card/add_item
    Authorization: Bearer <this comes from the first request>
    Content-Type: application/json
    
    {
      "variant_id": 1234,
      "email": "gift@card.com",
      "name": "John",
      "note": "Enjoy the gift card, John"
    }

---

### Spec tests
Spec tests can be written as normal however you have access to Spree testing support to run some
things. Use this where applicable since it may offer a more fully featured way of testing.

https://github.com/spree/spree/tree/master/core/lib/spree/testing_support

#### Controllers
To test Spree routes you can use things like `spree_get ...`, `spree_post ...` instead of
`get ...`, `post ...` for example.

#### Factories
It is advised to use Spree's factories where possible.

https://github.com/spree/spree/tree/master/core/lib/spree/testing_support/factories

---

### FTP

Snowgum uses FTP to communicate with Stamina, a common inventory system used by Snowgum and
Scout Shop.

#### Access
Between Snowgum and Scout Shop there are 4 FTP servers; 2 each for prod and transient. You can use
something like FileZilla (https://filezilla-project.org/) for access and testing/debugging. If you 
prefer, RubyMine has a "Remote Host" window which you can also use. 

* Snowgum
  * Prod Host: `172.31.14.197`
  * Transient Host: `10.65.138.114`
  * User (for both): `orderexport`
  * Password (for both): _see Joseph or network admin_
* Scout Shop
  * Prod Host: `172.31.5.205`
  * Transient Host: `10.65.138.115`
  * User (for both): `orderexport`
  * Password (for both): _see Joseph or network admin_

#### Workers
Snowgum uses workers to generate and read from txt files on the FTP server. To mimic
prod/transient behaviour it is important that your dev and test environments use
_/tmp/order/mvi_updates_ folder structure.

Snowgum and Scout Shop use different file naming conventions for the FTP text files. Snowgum
files: "SGM-6******"; Scout Shop files: "TSS-2******". Under production environment these files
get deleted once successfully processed.

__StaminaOrderGenerator__: This reads orders in a ready state and adds them to an export txt file to
dump on the FTP server.

__StaminaOrderUpdate__: Reads FTP file and updates order details and marks orders as shipped.

__StaminaProductUpdate__: Reads FTP file to mainly update stock quantities.

---

### Promotions
Promotions can be customised and new ones created. Depending on their defined rules they can be
given automatically when requirements are met, or manually when entering a code at checkout. Refer to
existing ones and [documentation](https://guides.spreecommerce.org/developer/core/promotions.html)
but the gist is they should all have an `#applicable?`, `#eligible?`, and `#actionable?` methods.

---

### Config options
Spree related config options can be found in _/config/initializers/spree.rb_. Refer to
[docs](https://guides.spreecommerce.org/developer/core/preferences.html#configuration-through-the-spree-initializer)
for more details.

#### Permitted attributes
If adding columns to existing Spree tables you need to set them as a permitted attributes in order
for them to save through controller actions. These are located in _/config/initializers/spree.rb_
also.

---

### Credit card gateways
In transient and development you can use a test gateway to mimic credit card payments. The gateway
you want is `Spree::Gateway::Bogus` and can be managed in _Configurations -> Payment Methods_. When
going through checkout, choose this payment method and use the following details to simulate a
successful payment:
* Credit card number: 4111 1111 1111 1111
* Expiry date: any future date
* CVV: any 3 digit number

---

### Redis
When switching back and forth between Scout Shop and Snowgum in development, you may get the
following error start the server: `WRONGTYPE Operation against a key holding the wrong kind of value
(Redis::CommandError)`.

To fix this you need to enter the Redis CLI and flush the database. Do this in the terminal with
`redis-cli` -> `FLUSHDB`. 

---

### Known issues

If you get an error `wrong argument type Class (expected Module)` in development I am yet to track 
this down, but a server restart can make it go away. So look out for it in the backend if API or
front end are not responding as expected. 
