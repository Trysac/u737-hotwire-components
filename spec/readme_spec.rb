# frozen_string_literal: true

require "spec_helper"

# Runs the examples of the README in the application of the specs.
RSpec.describe "README", type: :request do
  readme = File.read(File.expand_path("../README.md", __dir__))
  blocks = readme.scan(/^```(\w+)\n(.*?)^```$/m).group_by(&:first).transform_values { |found| found.map(&:last) }

  let(:book) { Book.find(1) }

  define_method(:example) { |language, text| blocks.fetch(language).find { |block| block.include?(text) } }

  def render_example(text)
    view.assign("book" => book, "books" => Book.order(:id))
    parse(view.render(inline: example("erb", text)))
  end

  blocks.fetch("erb").each_with_index do |source, index|
    it "renders the view example #{index + 1} with valid ids" do
      view.assign("book" => book, "books" => Book.order(:id))
      document = parse(view.render(inline: source))

      expect(document.css("[class^=hc-]")).not_to be_empty
      expect(repeated_ids(document) + dangling_references(document)).to be_empty
    end
  end

  it "opens the dialog that the button names" do
    document = render_example("commandfor")

    expect(document.at_css("button")["commandfor"]).to eq(document.at_css("dialog")["id"])
  end

  it "writes the edit form in the frame of the value" do
    form = render_example("form_with").at_css("turbo-frame#edit_title_book_1 form")

    expect(form["action"]).to eq("/books/1")
    expect(form.at_css("input[type=text]")["value"]).to eq("Dune")
  end

  it "saves the book and answers the message" do
    Object.class_eval(example("ruby", "BooksController"), "README.md")
    Book.create!(id: 9, title: "Old")
    patch "/books/9", { book: { title: "New" } }

    expect(Book.find(9).title).to eq("New")
    expect(parse(last_response.body).at_css("turbo-stream")["target"]).to eq("hc-toasts")
  end

  it "names the gem and the entry point as they are" do
    line = example("ruby", "git:")
    specification = Gem::Specification.load(File.expand_path("../library.gemspec", __dir__))

    expect(line).to include("gem \"#{specification.name}\"", "git: \"#{specification.homepage}\"")
    expect(specification.files).to include("lib/#{line[/require: "(.+)"/, 1]}.rb")
  end

  it "pins and registers every controller" do
    names = Dir[File.join(Trysac::HotwireComponents::Engine::CONTROLLERS, "*.js")].map { |file| File.basename(file, ".js") }
    script = example("js", "register")

    expect(example("ruby", "pin").scan(/pin "(\w+)", to: "\1\.js"/).flatten).to match_array(names)
    expect(script.scan(/from "(\w+)"/).flatten).to match_array(names)
    expect(script.scan(/register\("(.+)",/).flatten.map { |id| "#{id.tr("-", "_")}_controller" }).to match_array(names)
  end
end
