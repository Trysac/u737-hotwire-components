# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Helpers::Tabs do
  def tabs(count: 3, **)
    parse(view.hotwire_tabs(id: "book", label: "Book", **) do |list|
      count.times { |index| list.tab("Tab #{index}") { "Panel #{index}" } }
    end)
  end

  it "writes role=\"tablist\", 3 role=\"tab\" with one aria-selected=\"true\" and 3 panels" do
    expect(tabs.css('[role="tablist"]').map { |list| list["aria-label"] }).to eq(["Book"])
    expect(tabs.css('[role="tablist"] > [role="tab"]').map { |tab| tab["aria-selected"] }).to eq(%w[true false false])
    expect(tabs.css('[role="tabpanel"]').map(&:text)).to eq(["Panel 0", "Panel 1", "Panel 2"])
  end

  it "matches aria-controls and aria-labelledby" do
    buttons = tabs.css('[role="tab"]')
    panels = tabs.css('[role="tabpanel"]')

    expect(buttons.map { |tab| tab["aria-controls"] }).to eq(panels.map { |panel| panel["id"] })
    expect(panels.map { |panel| panel["aria-labelledby"] }).to eq(buttons.map { |tab| tab["id"] })
  end

  it "shows one panel and leaves one tab in the tab order" do
    document = tabs(selected: 1)

    expect(document.css('[role="tab"]').map { |tab| tab["tabindex"] }).to eq(%w[-1 0 -1])
    expect(document.css('[role="tabpanel"]').map { |panel| panel.key?("hidden") }).to eq([true, false, true])
  end

  it "rejects a selected tab that does not exist" do
    expect do
      tabs(selected: 3)
    end.to raise_error(ArgumentError, "selected must be the position of one of the 3 tabs, got 3")
    expect { tabs(selected: -1) }.to raise_error(ArgumentError, /got -1/)
    expect { tabs(count: 0) }.to raise_error(ArgumentError, /0 tabs/)
  end

  it "escapes the titles and keeps the HTML of the panels" do
    html = view.hotwire_tabs(id: "book", label: "Book") do |list|
      list.tab("<b>x</b>") { view.tag.em("y") }
    end

    expect(html).to include("&lt;b&gt;x&lt;/b&gt;", "<em>y</em>")
  end
end
