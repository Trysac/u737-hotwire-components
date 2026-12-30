# frozen_string_literal: true

require_relative "attributes"
require_relative "helpers/dialog"
require_relative "helpers/infinite_list"
require_relative "helpers/inline_edit"
require_relative "helpers/tabs"
require_relative "helpers/toast"

module Trysac
  module HotwireComponents
    # The five view helpers. The engine includes them in every view.
    #
    # Each helper takes any other HTML attribute. `class`, `data-controller` and `data-action` are
    # joined with the component's own; the ids, roles and ARIA references of a component are not replaced.
    # The texts the components add are translated with the keys under `hotwire_components`.
    module Helpers
      include Dialog
      include InfiniteList
      include InlineEdit
      include Tabs
      include Toast
    end
  end
end
