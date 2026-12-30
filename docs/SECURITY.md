# Security

- Titles, messages, values and attributes are escaped by Action View. Text is written as HTML only when the caller
  marked it as `html_safe` or wrote it in the block of a component. Do not mark text of a user as `html_safe`.
- `url:` and `next_page:` are written in links as they are. Do not take them from a user without checking them: a
  `javascript:` address would run in the page.
- `hotwire_inline_edit` shows a value; it checks no permission. Check in the controller who can read and edit it.
- The gem stores and logs nothing and makes no request. The browser asks for the pages that the application names.
