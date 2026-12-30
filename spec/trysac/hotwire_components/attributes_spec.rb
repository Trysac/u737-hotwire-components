# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Attributes do
  components = {
    "hotwire_dialog" => ["hc-dialog", ->(view, given) { view.hotwire_dialog(id: "a", title: "A", **given) }],
    "hotwire_tabs" => ["hc-tabs", lambda { |view, given|
      view.hotwire_tabs(id: "a", label: "A", **given) { |tabs| tabs.tab("One") }
    }],
    "hotwire_inline_edit" => ["hc-inline-edit", lambda { |view, given|
      view.hotwire_inline_edit(Book.find(1), :title, **given)
    }],
    "hotwire_toast" => ["hc-toast hc-toast--success", ->(view, given) { view.hotwire_toast("A", **given) }],
    "hotwire_infinite_list" => ["hc-infinite-list", lambda { |view, given|
      view.hotwire_infinite_list([], id: "a", next_page: nil, **given)
    }]
  }

  components.each do |name, (own_class, write)|
    it "joins `class` and `data` with the ones of #{name}" do
      element = parse(write.call(view, class: "big", data: { book_id: 7, controller: "mine" })).first_element_child

      expect(element["class"]).to eq("#{own_class} big")
      expect(element["data-book-id"]).to eq("7")
      expect(element["data-controller"].split.last).to eq("mine")
    end
  end

  it "gives `hc-dialog big` for `class: 'big'`" do
    expect(view.hotwire_dialog(id: "edit", title: "Edit", class: "big")).to include('class="hc-dialog big"')
  end

  it "takes a class as an array or as conditions" do
    html = view.hotwire_toast("A", class: ["big", { "red" => true, "blue" => false }])

    expect(parse(html).at_css("div")["class"]).to eq("hc-toast hc-toast--success big red")
  end

  it "keeps the actions of the component and of the caller" do
    merged = described_class.join({ data: { action: "a#b" } }, { "data-action" => "click->c#d" })

    expect(view.tag.div(**merged)).to eq('<div data-action="a#b click-&gt;c#d"></div>')
  end

  it "does not let the caller break the ids and the roles" do
    html = view.hotwire_toast("A", role: "none", "aria-live": "off", aria: { describedby: %w[x y] })

    expect(parse(html).at_css("div").to_h)
      .to include("role" => "status", "aria-live" => "off", "aria-describedby" => "x y")
  end
end
