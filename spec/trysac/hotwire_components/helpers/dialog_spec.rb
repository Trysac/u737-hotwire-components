# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Helpers::Dialog do
  def dialog(**, &)
    parse(view.hotwire_dialog(id: "edit", title: "Edit", **, &)).at_css("dialog")
  end

  it "names the dialog with the id of its title" do
    title = dialog.at_css("h2")

    expect(dialog["aria-labelledby"]).to eq(title["id"])
    expect(title.text).to eq("Edit")
    expect(dialog.to_h).to include("id" => "edit", "data-controller" => "hc-dialog")
  end

  it "writes data-controller=\"hc-dialog\" in the HTML" do
    expect(view.hotwire_dialog(id: "edit", title: "Edit")).to include('data-controller="hc-dialog"')
  end

  it "has a button that closes it and the content of the block" do
    element = dialog { view.tag.p("Content") }

    expect(element.at_css("button").to_h).to include("type" => "button", "data-action" => "hc-dialog#close")
    expect(element.at_css("button").text).to eq("Close")
    expect(element.at_css(".hc-dialog__body p").text).to eq("Content")
  end

  it "opens by itself only when asked", :aggregate_failures do
    expect(dialog["data-hc-dialog-open-value"]).to eq("false")
    expect(dialog(open: true)["data-hc-dialog-open-value"]).to eq("true")
    expect(dialog(open: true)["open"]).to be_nil
  end

  it "escapes the title" do
    html = view.hotwire_dialog(id: "edit", title: "<b>x</b>")

    expect(html).to include("&lt;b&gt;x&lt;/b&gt;")
    expect(html).not_to include("<b>")
  end

  it "rejects an id that ARIA references cannot use" do
    expect { view.hotwire_dialog(id: "my dialog", title: "Edit") }.to raise_error(ArgumentError, /without spaces/)
    expect { view.hotwire_dialog(id: nil, title: "Edit") }.to raise_error(ArgumentError, /got nil/)
  end

  it "translates the text it adds" do
    I18n.with_locale(:en) do
      I18n.backend.store_translations(:en, hotwire_components: { close: "Shut" })
      expect(dialog.at_css("button").text).to eq("Shut")
    end
  ensure
    I18n.reload!
  end
end
