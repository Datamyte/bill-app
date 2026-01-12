require_relative "boot"

# Replace "rails/all" (which loads ActiveRecord) with only the frameworks we need.
# Do not require ActiveRecord since we're using Mongoid.
require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"
require "action_cable/engine"
require "sprockets/railtie"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Myapp
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0

    # Use built-in async adapter for ActiveJob (background mail delivery)
    config.active_job.queue_adapter = :async

    config.generators do |g|
    g.orm :mongoid
    end

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be changed in config/initializers
    # or config/environments, and are distributed in the files
    # in config/initializers -- this file is imported automatically.

    # Only loads a smaller set of middleware suitable for API only apps.
    # Middleware like session, flash, cookies can be added back manually.
    # skipped by default!
    # config.api_only = true
  end
end
