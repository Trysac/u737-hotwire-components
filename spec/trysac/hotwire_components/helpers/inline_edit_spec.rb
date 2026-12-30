# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Helpers::InlineEdit do
  let(:book) { Book.find(1) }

  def frame(html)
    parse(html).at_css("turbo-frame#edit_title_book_1")
  end

  it "writes the value and a link to edit in the frame edit_title_book_1" do
    element = frame(view.hotwire_inline_edit(book, :title))

    expect(element.at_css("span").text).to eq("Dune")
    expect(element.at_css("a").to_h).to include("href" => "/books/1/edit")
    expect(element.at_css("a").text).to eq("Edit Title")
  end

  it "takes another address" do
    expect(frame(view.hotwire_inline_edit(book, :title, url: "/names/1")).at_css("a")["href"]).to eq("/names/1")
  end

  it "writes the form of the edit page in the same frame" do
    element = frame(view.hotwire_inline_edit(book, :title) { view.text_field(:book, :title, value: book.title) })

    expect(element.at_css("input")["value"]).to eq("Dune")
    expect(element.at_css("a")).to be_nil
  end

  it "escapes the value" do
    book.title = "<b>x</b>"

    expect(view.hotwire_inline_edit(book, :title)).to include("&lt;b&gt;x&lt;/b&gt;")
  end

  it "rejects a record without an id and an attribute that does not exist" do
    expect { view.hotwire_inline_edit(Book.new, :title) }.to raise_error(ArgumentError, "the book must be saved first")
    expect { view.hotwire_inline_edit(book, :author) }.to raise_error(ArgumentError, "unknown attribute :author")
  end
end
