# frozen_string_literal: true

module Trysac
  module HotwireComponents
    module Helpers
      # The value that is edited in its place.
      module InlineEdit
        # Writes a `turbo-frame` with the value of an attribute and a link to edit it. With a block,
        # writes the same frame around the block: the edit page puts its form there and Turbo swaps
        # one for the other.
        #
        # @param record [ActiveRecord::Base] a saved record
        # @param attribute [Symbol] the attribute to show
        # @param url [String, nil] the address of the edit page; the record's own edit route by default
        # @param attributes [Hash] other HTML attributes
        # @yield the form, on the edit page
        # @return [ActiveSupport::SafeBuffer] the HTML
        # @raise [ArgumentError] when the record is not saved or has no such attribute
        def hotwire_inline_edit(record, attribute, url: nil, **attributes, &block)
          raise ArgumentError, "the #{record.model_name.human.downcase} must be saved first" unless record.persisted?
          raise ArgumentError, "unknown attribute #{attribute.inspect}" unless record.has_attribute?(attribute)

          own = { id: dom_id(record, "edit_#{attribute}"), class: "hc-inline-edit" }
          content = block ? capture(&block) : hc_inline_value(record, attribute, url)
          tag.turbo_frame(content, **Attributes.join(own, attributes))
        end

        private

        def hc_inline_value(record, attribute, url)
          name = record.class.human_attribute_name(attribute)
          label = I18n.t("hotwire_components.edit", attribute: name, default: "Edit %<attribute>s")
          safe_join([tag.span(record[attribute], class: "hc-inline-edit__value"), " ",
                     link_to(label, url || edit_polymorphic_path(record), class: "hc-inline-edit__link")])
        end
      end
    end
  end
end
