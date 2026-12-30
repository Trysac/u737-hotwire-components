# frozen_string_literal: true

module Trysac
  module HotwireComponents
    # The method the engine adds to `turbo_stream`.
    module TurboStreamHelper
      # Appends a toast to the element that holds them.
      #
      # @param message [String] the text
      # @param type [Symbol] the type of `hotwire_toast`
      # @param target [String] the id of the element that holds the toasts
      # @param attributes [Hash] other HTML attributes of the toast
      # @return [ActiveSupport::SafeBuffer] the `turbo-stream` element
      def hc_toast(message, type: :success, target: "hc-toasts", **attributes)
        append(target, @view_context.hotwire_toast(message, type: type, **attributes))
      end
    end
  end
end
