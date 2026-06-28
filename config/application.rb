require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module Parsnipp
  class Application < Rails::Application
    config.load_defaults 8.0
    config.autoload_lib(ignore: %w[assets tasks])
    config.active_job.queue_adapter = :sidekiq
    config.generators.system_tests = nil
    config.active_storage.variant_processor = :disabled
  end
end
