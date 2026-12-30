# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Engine, type: :request do
  let(:document) { parse(last_response.body) }

  it "adds the helpers to the views of an application with turbo-rails" do
    get "/library"

    expect(last_response.status).to eq(200)
    expect(document.css("dialog, [role=tablist], turbo-frame, [role=alert]").map(&:name).uniq)
      .to contain_exactly("dialog", "div", "turbo-frame")
  end

  it "repeats no id and has no aria-* reference to an id that does not exist" do
    get "/library"

    expect(document.css("[id]").size).to be > 15
    expect(repeated_ids(document)).to be_empty
    expect(dangling_references(document)).to be_empty
  end

  it "answers a turbo-stream that appends to hc-toasts" do
    get "/library/toast"
    stream = document.at_css("turbo-stream")

    expect(last_response.media_type).to eq("text/vnd.turbo-stream.html")
    expect(stream.to_h).to eq("action" => "append", "target" => "hc-toasts")
    expect(stream.at_css("template").inner_html).to include('role="status"', "Saved")
  end

  it "adds the controllers to the asset path" do
    expect(Rails.application.config.assets.paths).to include(described_class::CONTROLLERS)
    expect(Rails.application.config.assets.precompile).to include("hc_tabs_controller.js")
  end

  it "ships the controllers in the gem" do
    files = Gem::Specification.load(File.expand_path("../../../library.gemspec", __dir__)).files

    expect(files.grep(/_controller\.js\z/).size).to eq(4)
  end
end
