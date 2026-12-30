# frozen_string_literal: true

# Writes HTML with a view of the application and reads it.
module Html
  def view
    @view ||= LibraryController.new.tap do |controller|
      controller.request = ActionDispatch::TestRequest.create
    end.view_context
  end

  def parse(html)
    Nokogiri::HTML5.fragment(html)
  end

  # Returns the ids that appear more than once.
  def repeated_ids(document)
    document.css("[id]").map { |node| node["id"] }.tally.select { |_, count| count > 1 }.keys
  end

  # Returns the ARIA references to an id that the document does not have.
  def dangling_references(document)
    names = %w[aria-labelledby aria-controls aria-describedby aria-owns]
    ids = document.css("[id]").map { |node| node["id"] }
    names.flat_map { |name| document.css("[#{name}]").flat_map { |node| node[name].split } } - ids
  end
end
