# frozen_string_literal: true

require "spec_helper"

# Compares the HTML with the source of the controllers. The controllers are not run here.
RSpec.describe "Stimulus controllers" do
  let(:folder) { Trysac::HotwireComponents::Engine::CONTROLLERS }
  let(:document) { parse(view.render(template: "library/show")) }

  before { view.assign("books" => Book.order(:id)) }

  def source(identifier)
    File.read(File.join(folder, "#{identifier.tr("-", "_")}_controller.js"))
  end

  def declaration(kind, value)
    return /static targets = .*"#{value}"/ if kind == "target"

    /static values = .*\b#{kind.delete_suffix("-value")}:/
  end

  def attributes(pattern)
    document.css("*").flat_map { |node| node.to_h.to_a }.select { |name, _| name.match?(pattern) }
  end

  it "has 4 modules that import only @hotwired/stimulus" do
    files = Dir[File.join(folder, "*.js")]
    imports = files.map { |file| File.read(file).scan(/^import .* from "(.+)"$/).flatten }

    expect(files.map { |file| File.basename(file, "_controller.js") })
      .to contain_exactly("hc_dialog", "hc_infinite_list", "hc_tabs", "hc_toast")
    expect(imports).to all(eq(["@hotwired/stimulus"]))
  end

  it "has a method for each data-action" do
    actions = attributes(/\Adata-action\z/).flat_map { |_, value| value.split }.uniq
    missing = actions.reject do |action|
      identifier, method = action.split("->").last.split("#")
      source(identifier).match?(/^  #{method}\(.*\) \{$/)
    end

    expect(actions.size).to eq(7)
    expect(missing).to be_empty
  end

  it "declares each target and each value the HTML has" do
    missing = attributes(/\Adata-hc-.*-(target|value)\z/).uniq.reject do |name, value|
      identifier, kind = name.match(/\Adata-(hc-(?:dialog|tabs|toast|infinite-list))-(.+)\z/).captures
      source(identifier).match?(declaration(kind, value))
    end

    expect(missing).to be_empty
  end

  it "has a controller for each identifier" do
    identifiers = attributes(/\Adata-controller\z/).map(&:last).uniq

    expect(identifiers).to contain_exactly("hc-dialog", "hc-tabs", "hc-toast", "hc-infinite-list")
  end
end
