# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::HotwireComponents::Helpers::InfiniteList do
  def list(**)
    parse(view.hotwire_infinite_list(%w[a b], id: "books", **) { |item| view.tag.p(item) }).first_element_child
  end

  it "asks for the next page with a turbo-frame that has loading=\"lazy\"" do
    frame = list(next_page: "/books?page=2").at_css("turbo-frame")

    expect(frame.to_h).to include("id" => "books-page-2", "src" => "/books?page=2", "loading" => "lazy")
    expect(frame.at_css("a")["href"]).to eq("/books?page=2")
    expect(frame.css("p")).to be_empty
  end

  it "has no frame on the last page" do
    expect(list(next_page: nil).at_css("turbo-frame")).to be_nil
    expect(list(next_page: nil).css("p").map(&:text)).to eq(%w[a b])
  end

  it "answers page 2 in the frame that asked for it" do
    page = list(next_page: "/books?page=3", page: "2")

    expect(page.name).to eq("turbo-frame")
    expect(page.to_h).to eq("id" => "books-page-2")
    expect(page.at_css("turbo-frame")["id"]).to eq("books-page-3")
  end

  it "has a status region on the first page only" do
    expect(list(next_page: nil).css('[role="status"]').size).to eq(1)
    expect(list(next_page: nil, page: 2).css('[role="status"]')).to be_empty
  end

  it "takes a missing page parameter as page 1 and rejects one that is not a number" do
    expect(list(next_page: nil, page: nil)["id"]).to eq("books")
    expect { list(next_page: nil, page: "x") }.to raise_error(ArgumentError, 'page must be a number from 1, got "x"')
    expect { list(next_page: nil, page: 0) }.to raise_error(ArgumentError, /got 0/)
  end

  it "escapes the items" do
    html = view.hotwire_infinite_list(["<b>x</b>"], id: "books", next_page: nil, &:itself)

    expect(html).to include("&lt;b&gt;x&lt;/b&gt;")
  end
end
