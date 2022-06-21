<img src="https://img.shields.io/static/v1?label=Build&message=success&color=success" alt="build success" /> <img src="https://img.shields.io/static/v1?label=Spree&message=4.4&color=blue" alt="Spree version" /> 

# Snowgum
Store application, Rails API based with Spree 4.4 using for Vue-storefront2.

# Run and Install
<img src="https://img.shields.io/static/v1?label=Ruby&message=3.0.3&color=red" alt="Ruby version" /> <img src="https://img.shields.io/static/v1?label=Rails&message=6.1.4.4&color=red" alt="Rails version" /> <img src="https://img.shields.io/static/v1?label=Node&message=18.2.0&color=blueviolet" alt="Node version" />

Need Ruby version `3.0.3`, Rails version `6.1.4.4`, Node version `18.2.0`

Simply run(no dockerize run) `bin/setup-no-docker`

# Spree MVC and API generate


| Command | Description |
| ------ | ------ |
| `rails g spree:backend:copy_views` | Admin dashboard view generate |
| `bin/rails generate --help` | See all Spree command |

Want to customise Spree? [Link here](https://stackoverflow.com/questions/37533643/how-do-i-customize-the-views-for-spree)

## Deploy in the cloud

[![Deploy](https://www.herokucdn.com/deploy/button.svg)](https://heroku.com/deploy)

<a href="https://render.com/deploy?repo=https://github.com/spree/spree_starter/tree/main">
  <img src="https://render.com/images/deploy-to-render-button.svg" alt="Deploy to Render" height=32>
</a>

## Local Installation

### Using Docker (Recommended)
#### Install required tools and dependencies:

  * [Docker](https://www.docker.com/community-edition#/download)

#### Run setup script

```bash
bin/setup
```

This will automatically launch the application at `http://localhost:4000/admin`

#### (Optional) Import sample data such as products, categories, etc

```bash
docker-compose run web rake spree_sample:load
```

#### Launching local server

```bash
docker-compose up
```

### Without Docker (not recommended for beginners)

#### Install required tools and dependencies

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

#### Run setup script

```bash
bin/setup-no-docker
```

## Adding Storefront

Spree is a [headless e-commerce platform](https://dev-docs.spreecommerce.org/getting-started/headless-commerce) which you can use with any storefront you like. We have pre-built integrations with:

* [Next.js Commerce](https://dev-docs.spreecommerce.org/storefronts/next.js-commerce)
* [Vue Storefront](https://dev-docs.spreecommerce.org/storefronts/vue-storefront)

## Updating

### Connect to the docker container
```bash
docker-compose run web bash
```

### Run update commands

```
bundle update
bin/rails spree:install:migrations
bin/rails db:migrate
```

For additional instructions please visit [Spree Upgrade Guides](https://dev-docs.spreecommerce.org/upgrades)

## Development

### Launching rails console

```bash
docker-compose run web rails c
```

### Launching bash console

```bash
docker-compose run web bash
```

## Customization
### Adding new gems

Update `Gemfile` and run

```bash
bundle install
docker-compose build
```

You will need to restart the server if running:

```bash
docker-compose restart
```

## Environment variables

| variable | description | default value |
|---|---|---|
| DEBUG_ASSETS | Enables/disables [asset debugging in development](https://guides.rubyonrails.org/asset_pipeline.html#turning-debugging-off) | false |
| DB_POOL | database connection pool | 5 |
| MEMCACHED_POOL_SIZE | memcache connection pool | 5 |
| SENDGRID_API_KEY | API key to interface Sendgrid API | |

## Help Link
Its using a startup template [check here](https://github.com/spree/spree_starter)
