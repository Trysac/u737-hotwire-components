# frozen_string_literal: true

require "rails/engine"

module Trysac
  module HotwireComponents
    # Adds the helpers to every view, `hc_toast` to `turbo_stream` and the controllers to the asset path.
    class Engine < ::Rails::Engine
      # The folder with the four Stimulus controllers.
      CONTROLLERS = File.expand_path("javascript/controllers", __dir__).freeze

      initializer "trysac.hotwire_components.assets" do |app|
        next unless app.config.respond_to?(:assets)

        assets = app.config.assets
        assets.paths = [*assets.paths, CONTROLLERS]
        assets.precompile += Dir.children(CONTROLLERS).sort if assets.precompile
      end

      initializer "trysac.hotwire_components.helpers" do
        ActiveSupport.on_load(:action_view) { include Trysac::HotwireComponents::Helpers }
        ActiveSupport.on_load(:turbo_streams_tag_builder) { include Trysac::HotwireComponents::TurboStreamHelper }
      end
    end
  end
end
