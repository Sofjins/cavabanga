module Api
  module V1
    class BaseController < ActionController::API
      private

      def vox_client
        @vox_client ||= VoxLab::Client.new
      end

      def render_result(result)
        render json: result
      rescue VoxLab::ApiError => e
        render json: { error: e.message, status: e.status }, status: e.status
      end
    end
  end
end
