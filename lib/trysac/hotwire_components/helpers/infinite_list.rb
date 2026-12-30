# frozen_string_literal: true

module Trysac
  module HotwireComponents
    module Helpers
      # The list that loads its next page when the reader gets to the end.
      module InfiniteList
        # Writes one page of a list and, when there is another one, a lazy `turbo-frame` that asks
        # for it. The same call writes every page: page 1 has the list around it and the others the
        # frame that asked for them.
        #
        # @param items [Enumerable] the items of this page
        # @param id [String] the id of the list, the same on every page
        # @param next_page [String, nil] the address of the next page; nil on the last one
        # @param page [Integer, String, nil] the number of this page, from 1; `params[:page]` can be given as it is
        # @param attributes [Hash] other HTML attributes, for the element around the page
        # @yieldparam item [Object] an item to write
        # @return [ActiveSupport::SafeBuffer] the HTML
        # @raise [ArgumentError] when the id is not valid or the page is not a number from 1
        def hotwire_infinite_list(items, id:, next_page:, page: 1, **attributes, &)
          id = Attributes.id(id)
          page = hc_page_number(page)
          parts = items.map { |item| capture(item, &) }
          parts << hc_next_page("#{id}-page-#{page + 1}", next_page) if next_page
          return hc_first_page(id, parts, attributes) if page == 1

          tag.turbo_frame(safe_join(parts), **Attributes.join({ id: "#{id}-page-#{page}" }, attributes))
        end

        private

        def hc_page_number(page)
          number = Integer(page.presence || 1, exception: false)
          return number if number&.positive?

          raise ArgumentError, "page must be a number from 1, got #{page.inspect}"
        end

        def hc_first_page(id, parts, attributes)
          own = { id: id, class: "hc-infinite-list",
                  data: { controller: "hc-infinite-list", action: "turbo:frame-load->hc-infinite-list#announce",
                          hc_infinite_list_message_value: I18n.t("hotwire_components.loaded",
                                                                 default: "More items loaded") } }
          status = tag.div(role: "status", class: "hc-infinite-list__status",
                           data: { hc_infinite_list_target: "status" })
          tag.div(safe_join([status, *parts]), **Attributes.join(own, attributes))
        end

        def hc_next_page(id, address)
          link = link_to(I18n.t("hotwire_components.load_more", default: "Load more"), address)
          tag.turbo_frame(link, id: id, src: address, loading: "lazy", data: { hc_infinite_list_target: "page" })
        end
      end
    end
  end
end
