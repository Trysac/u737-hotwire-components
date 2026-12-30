# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Helpers::Toast do
  it "writes role=\"status\" for :success and role=\"alert\" for :error" do
    expect(view.hotwire_toast("Saved", type: :success)).to include('role="status"', "Saved")
    expect(view.hotwire_toast("Saved", type: :error)).to include('role="alert"')
  end

  it "has a role for every type" do
    roles = %i[success info warning error].to_h do |type|
      [type, parse(view.hotwire_toast("Saved", type: type)).at_css(".hc-toast--#{type}")["role"]]
    end

    expect(roles).to eq(success: "status", info: "status", warning: "alert", error: "alert")
  end

  it "raises ArgumentError with the valid types for another one" do
    expect { view.hotwire_toast("Saved", type: :other) }
      .to raise_error(ArgumentError, "type must be one of success, info, warning, error, got :other")
  end

  it "has a button that removes it" do
    button = parse(view.hotwire_toast("Saved")).at_css("button")

    expect(button.to_h).to include("type" => "button", "data-action" => "hc-toast#dismiss")
    expect(button.text).to eq("Dismiss")
  end

  it "escapes the message" do
    expect(view.hotwire_toast("<b>x</b>")).to include("&lt;b&gt;x&lt;/b&gt;")
  end
end
