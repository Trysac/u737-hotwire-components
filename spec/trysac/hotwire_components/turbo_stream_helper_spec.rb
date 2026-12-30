# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::TurboStreamHelper do
  let(:stream) { Turbo::Streams::TagBuilder.new(view) }

  it "takes a type, a target and attributes" do
    element = parse(stream.hc_toast("Lost", type: :error, target: "messages", class: "big")).at_css("turbo-stream")

    expect(element["target"]).to eq("messages")
    expect(element.at_css("template").inner_html).to include('role="alert"', 'class="hc-toast hc-toast--error big"')
  end

  it "escapes the message" do
    expect(stream.hc_toast("<b>x</b>")).to include("&lt;b&gt;x&lt;/b&gt;")
  end
end
