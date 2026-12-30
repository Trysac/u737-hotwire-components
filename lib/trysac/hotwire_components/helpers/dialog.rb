# frozen_string_literal: true

module Trysac
  module HotwireComponents
    module Helpers
      # The modal dialog.
      module Dialog
        # Writes a `dialog` element with a title and a close button. The browser keeps the focus
        # inside it, closes it with Escape and gives the focus back.
        #
        # @param id [String] the id of the dialog, which a button names in `commandfor`
        # @param title [String] the title, also the accessible name
        # @param open [Boolean] whether the dialog opens as soon as it is on the page
        # @param attributes [Hash] other HTML attributes
        # @yield the content of the dialog
        # @return [ActiveSupport::SafeBuffer] the HTML
        # @raise [ArgumentError] when the id is empty or has a space
        def hotwire_dialog(id:, title:, open: false, **attributes, &block)
          id = Attributes.id(id)
          own = { id: id, class: "hc-dialog", aria: { labelledby: "#{id}-title" },
                  data: { controller: "hc-dialog", hc_dialog_open_value: open ? true : false,
                          action: "click->hc-dialog#backdrop turbo:before-cache@window->hc-dialog#close" } }

          tag.dialog(**Attributes.join(own, attributes)) do
            safe_join([tag.h2(title, id: "#{id}-title", class: "hc-dialog__title"),
                       tag.div(block && capture(&block), class: "hc-dialog__body"), hc_dialog_close])
          end
        end

        private

        def hc_dialog_close
          tag.button(I18n.t("hotwire_components.close", default: "Close"),
                     type: "button", class: "hc-dialog__close", data: { action: "hc-dialog#close" })
        end
      end
    end
  end
end
