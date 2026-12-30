# Architecture

## Overview

The gem is a Rails engine. It adds view helpers to Action View, one helper to the Turbo Stream builder and a folder of
Stimulus controllers to the asset path. It keeps no state.

| File in `lib/trysac/hotwire_components/` | Content |
|---|---|
| `engine.rb` | `Engine`: the initializers and `CONTROLLERS`, the folder of the JavaScript files |
| `helpers.rb` | `Helpers`: includes the modules of the components and what they share |
| `helpers/dialog.rb`, `tabs.rb`, `inline_edit.rb`, `toast.rb`, `infinite_list.rb` | One component each |
| `attributes.rb` | `Attributes`: joins the attributes of a component with the ones of the caller and checks ids |
| `turbo_stream_helper.rb` | `TurboStreamHelper#hc_toast` |
| `javascript/controllers/` | Four ES modules that import only `@hotwired/stimulus` |

## Decisions

- Ids come from the `id` the caller gives (`edit-title`, `book-tab-0`), so two components in one page do not repeat
  them and the HTML is the same in every request.
- The caller's `class`, `data-controller` and `data-action` are joined with the ones of the component. For ids, roles
  and ARIA references the component wins, because the rest of its HTML depends on them.
- The HTML is complete before JavaScript runs. Tabs hide the panels that are not selected on the server.
- The infinite list puts the next page in a lazy Turbo Frame inside the current page, so a new page is added after the
  items and does not replace them. The frame has a link for when JavaScript is not available.
- Wrong arguments raise `ArgumentError` with the valid values.

[ADR 0002](decisions/0002-accessible-hotwire-components-as-a-rails-engine.md) explains why the gem is an engine.
