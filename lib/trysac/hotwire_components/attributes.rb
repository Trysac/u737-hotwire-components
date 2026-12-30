# frozen_string_literal: true

module Trysac
  module HotwireComponents
    # Joins the attributes a component needs with the ones its caller gives.
    module Attributes
      # The attributes that hold a list of words: both lists are kept. For any other attribute
      # the component's own value stays, because its ARIA roles and its controller depend on it.
      LISTS = %w[class data-controller data-action].freeze

      module_function

      # @param own [Hash] the attributes of the component
      # @param given [Hash] the attributes of the caller, with `data:` and `aria:` as hashes or as `"data-x"` keys
      # @return [Hash{String => Object}] one value per attribute name
      def join(own, given)
        flatten(own).merge(flatten(given)) do |name, ours, theirs|
          LISTS.include?(name) ? words(ours, theirs) : ours
        end
      end

      # @param id [String, Symbol] the id a component is given
      # @return [String] the same id
      # @raise [ArgumentError] when it is empty or has a space, which would break the ARIA references to it
      def id(id)
        text = id.to_s
        raise ArgumentError, "id must be a word without spaces, got #{id.inspect}" unless text.match?(/\A\S+\z/)

        text
      end

      # Writes `data: { a_b: 1 }` as `"data-a-b" => "1"`, the way Rails does.
      def flatten(attributes)
        attributes.each_with_object({}) do |(key, value), flat|
          next flat[key.to_s] = value unless value.is_a?(Hash) && %w[data aria].include?(key.to_s)

          value.compact.each { |name, inner| flat["#{key}-#{name.to_s.dasherize}"] = text(key.to_s, inner) }
        end
      end

      # Returns the text of one `data:` or `aria:` value.
      def text(group, value)
        return value.to_s if value.is_a?(String) || value.is_a?(Symbol)

        group == "aria" && value.is_a?(Array) ? value.join(" ") : value.to_json
      end

      # Joins two lists of words; a class may also be an array or a hash of conditions.
      def words(*lists)
        ActionController::Base.helpers.token_list(*lists)
      end
    end
  end
end
