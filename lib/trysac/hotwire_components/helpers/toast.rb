# frozen_string_literal: true

module Trysac
  module HotwireComponents
    module Helpers
      # The short message.
      module Toast
        # The role of each type: an `alert` interrupts what a screen reader says, a `status` waits.
        ROLES = { success: "status", info: "status", warning: "alert", error: "alert" }.freeze

        # Writes a message with a button that removes it. It does not go away by itself, so that
        # everyone has time to read it.
        #
        # @param message [String] the text
        # @param type [Symbol] `:success`, `:info`, `:warning` or `:error`
        # @param attributes [Hash] other HTML attributes
        # @return [ActiveSupport::SafeBuffer] the HTML
        # @raise [ArgumentError] when the type is another one
        def hotwire_toast(message, type: :success, **attributes)
          role = ROLES.fetch(type.to_sym) do
            raise ArgumentError, "type must be one of #{ROLES.keys.join(", ")}, got #{type.inspect}"
          end

          own = { role: role, class: "hc-toast hc-toast--#{type}", data: { controller: "hc-toast" } }
          tag.div(**Attributes.join(own, attributes)) do
            safe_join([tag.span(message, class: "hc-toast__message"), hc_toast_dismiss])
          end
        end

        private

        def hc_toast_dismiss
          tag.button(I18n.t("hotwire_components.dismiss", default: "Dismiss"),
                     type: "button", class: "hc-toast__dismiss", data: { action: "hc-toast#dismiss" })
        end
      end
    end
  end
end
