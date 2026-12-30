# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"
ENV["DATABASE_URL"] = "sqlite3::memory:"

require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rack/test"
require "trysac/hotwire_components"

# A small Rails application that uses the engine. Its views are in `spec/support/app`.
class LibraryApp < Rails::Application
  config.load_defaults 8.1
  config.root = File.expand_path("app", __dir__)
  config.eager_load = false
  config.secret_key_base = "only-for-the-specs"
  config.logger = Logger.new(nil)
  config.hosts.clear
  # As `config/environments/test.rb` of a new Rails application does: the specs post without a page.
  config.action_controller.allow_forgery_protection = false
  config.action_dispatch.show_exceptions = :none
  # What an asset pipeline gem sets; none is installed here.
  config.assets = ActiveSupport::OrderedOptions.new.merge(paths: [], precompile: [])

  routes.append do
    resources :books, only: %i[index edit update]
    get "library", to: "library#show"
    get "library/toast", to: "library#toast"
  end
end

LibraryApp.initialize!

ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define do
  create_table(:books) { |table| table.string :title }
end

class Book < ActiveRecord::Base
end

Book.create!(id: 1, title: "Dune")
Book.create!(id: 2, title: "Emma")

# Answers the pages of the application.
class LibraryController < ActionController::Base
  def show
    @books = Book.order(:id)
  end

  def toast
    render turbo_stream: turbo_stream.hc_toast("Saved")
  end
end
