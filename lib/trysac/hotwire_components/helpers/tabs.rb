# frozen_string_literal: true

module Trysac
  module HotwireComponents
    module Helpers
      # The set of tabs.
      module Tabs
        # Collects the tabs a view declares.
        class List
          # @return [Array<Array(String, String)>] the title and the content of each tab
          attr_reader :tabs

          # @param view [ActionView::Base] the view that declares the tabs
          def initialize(view)
            @view = view
            @tabs = []
          end

          # Adds a tab.
          #
          # @param title [String] the text of the tab
          # @yield the content of its panel
          # @return [nil]
          def tab(title, &block)
            @tabs << [title, block && @view.capture(&block)]
            nil
          end
        end

        # Writes a `tablist` with one panel per tab. Only the selected tab is in the tab order; the
        # arrow keys, Home and End move between them.
        #
        # @param id [String] the prefix of the ids, different for each set of tabs on a page
        # @param label [String] the accessible name of the set
        # @param selected [Integer] the position of the tab that starts open, from 0
        # @param attributes [Hash] other HTML attributes
        # @yieldparam tabs [List] takes the tabs
        # @return [ActiveSupport::SafeBuffer] the HTML
        # @raise [ArgumentError] when there are no tabs, `selected` is not one of them or the id is not valid
        def hotwire_tabs(id:, label:, selected: 0, **attributes, &)
          id = Attributes.id(id)
          list = List.new(self)
          capture(list, &)
          unless (0...list.tabs.size).cover?(selected)
            raise ArgumentError, "selected must be the position of one of the #{list.tabs.size} tabs, got #{selected}"
          end

          own = { id: id, class: "hc-tabs", data: { controller: "hc-tabs" } }
          tag.div(hc_tab_parts(id, label, selected, list.tabs), **Attributes.join(own, attributes))
        end

        private

        def hc_tab_parts(id, label, selected, tabs)
          buttons = tabs.each_with_index.map { |(title, _), index| hc_tab(id, title, index, index == selected) }
          panels = tabs.each_with_index.map { |(_, content), index| hc_panel(id, content, index, index == selected) }
          safe_join([tag.div(safe_join(buttons), role: "tablist", aria: { label: label }), *panels])
        end

        def hc_tab(id, title, index, selected)
          tag.button(title, type: "button", role: "tab", id: "#{id}-tab-#{index}", tabindex: selected ? 0 : -1,
                            aria: { selected: selected, controls: "#{id}-panel-#{index}" },
                            data: { hc_tabs_target: "tab", action: "hc-tabs#select keydown->hc-tabs#move" })
        end

        def hc_panel(id, content, index, selected)
          tag.div(content, role: "tabpanel", id: "#{id}-panel-#{index}", tabindex: 0, hidden: !selected,
                           aria: { labelledby: "#{id}-tab-#{index}" }, data: { hc_tabs_target: "panel" })
        end
      end
    end
  end
end
