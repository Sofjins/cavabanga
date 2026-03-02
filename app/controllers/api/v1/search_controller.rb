module Api
  module V1
    class SearchController < BaseController
      def users
        render_result vox_client.search_users_ai(request.query_parameters)
      end

      def text
        render_result vox_client.search_text(request.query_parameters)
      end

      def raw
        render_result vox_client.search_raw(params[:subject], request.query_parameters)
      end
    end
  end
end
