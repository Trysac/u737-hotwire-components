# hotwire-components

Accessible view components for Rails and Hotwire: dialog, tabs, inline edit, toast and infinite list. They are view
helpers that write the roles, the names and the ids that a screen reader needs, with Turbo Frames, Turbo Streams and
four small Stimulus controllers.

Gem `u737-hotwire-components`, module `Trysac::HotwireComponents`. Ruby 4.0 or newer, Rails 8.1 and turbo-rails 2.

## Installation

The gem is not on rubygems.org. Add it from the repository to the `Gemfile`:

```ruby
gem "u737-hotwire-components", git: "https://github.com/Trysac/u737-hotwire-components", require: "trysac/hotwire_components"
```

Then run `bundle install`. The engine adds the helpers to every view.

The HTML works without JavaScript for the inline edit and for the links of the infinite list. The other components need
their Stimulus controllers. The engine adds their folder to the asset path. With importmap-rails, pin them in
`config/importmap.rb`:

```ruby
pin "hc_dialog_controller", to: "hc_dialog_controller.js"
pin "hc_tabs_controller", to: "hc_tabs_controller.js"
pin "hc_toast_controller", to: "hc_toast_controller.js"
pin "hc_infinite_list_controller", to: "hc_infinite_list_controller.js"
```

and register them in `app/javascript/controllers/index.js`, where `application` is your Stimulus application:

```js
import HcDialogController from "hc_dialog_controller"
import HcTabsController from "hc_tabs_controller"
import HcToastController from "hc_toast_controller"
import HcInfiniteListController from "hc_infinite_list_controller"

application.register("hc-dialog", HcDialogController)
application.register("hc-tabs", HcTabsController)
application.register("hc-toast", HcToastController)
application.register("hc-infinite-list", HcInfiniteListController)
```

The gem has no CSS. Each component has a class to style: `hc-dialog`, `hc-tabs`, `hc-inline-edit`, `hc-toast` and
`hc-infinite-list`.

## Usage

### Dialog

```erb
<button type="button" commandfor="edit" command="show-modal">Edit the book</button>

<%= hotwire_dialog(id: "edit", title: "Edit") do %>
  <p>Change the title of the book.</p>
<% end %>
```

`open: true` opens it as a modal when the controller connects, which is useful for a dialog that arrives in a Turbo
Frame.

### Tabs

```erb
<%= hotwire_tabs(id: "book", label: "Book") do |tabs| %>
  <% tabs.tab("Details") do %>
    <p>Written in 1965.</p>
  <% end %>
  <% tabs.tab("Reviews") do %>
    <p>No reviews yet.</p>
  <% end %>
<% end %>
```

`selected: 1` shows the second tab first. The arrow keys, Home and End move between the tabs.

### Inline edit

The page shows the value and a link to the edit page of the record:

```erb
<%= hotwire_inline_edit(@book, :title) %>
```

The edit page writes its form in the same frame, so that Turbo replaces only the value:

```erb
<%= hotwire_inline_edit(@book, :title) do %>
  <%= form_with(model: @book) do |form| %>
    <%= form.label :title %>
    <%= form.text_field :title %>
    <%= form.submit %>
  <% end %>
<% end %>
```

`url:` changes the address of the link. The attribute must be a column (or a declared attribute) of a saved record.

### Toast

Put the place for the messages in the layout:

```erb
<div id="hc-toasts" aria-live="polite">
  <%= hotwire_toast("Welcome", type: :info) %>
</div>
```

and add messages to it from a controller:

```ruby
class BooksController < ActionController::Base
  def update
    book = Book.find(params[:id])
    book.update!(params.expect(book: [:title]))
    render turbo_stream: turbo_stream.hc_toast("Saved")
  end
end
```

The types are `:success` and `:info` (`role="status"`), and `:warning` and `:error` (`role="alert"`). `target:` changes
the id of the place.

### Infinite list

```erb
<%= hotwire_infinite_list(@books, id: "books", page: params[:page], next_page: books_path(page: 2)) do |book| %>
  <p><%= book.title %></p>
<% end %>
```

`next_page:` is the address of the next page, or `nil` on the last one. That address answers with the same helper and
its own `page:`. The browser asks for a page when its "Load more" link becomes visible.

## Options

- Every helper takes HTML attributes. `class`, `data-controller` and `data-action` are joined with the ones of the
  component, so `class: "big"` gives `class="hc-dialog big"`. The ids and roles of the component cannot be changed.
- Text is escaped. Only text you marked as `html_safe`, and what a block writes, is HTML.
- The words the components add can be translated: `hotwire_components.close`, `edit` (with `%{attribute}`), `dismiss`,
  `loaded` and `load_more`.

## Limits

- The JavaScript controllers were not run in a browser. The specs test the HTML and compare its targets, values and
  actions with the source of the controllers.
- The asset path was tested through the Rails configuration, not with Propshaft, Sprockets or importmap-rails.
- `commandfor` and `command` need a recent browser. In others, call `showModal()` on the dialog.

## How to verify

```bash
bundle install
bundle exec rspec
ruby scripts/check.rb
```

`ruby scripts/check.rb` runs every gate and also needs Semgrep, gitleaks and OSV-Scanner. The specs start a Rails
application and run the Ruby and ERB examples of this file. They read the `Gemfile` line and the JavaScript, but do not
run them.

## License

MIT
