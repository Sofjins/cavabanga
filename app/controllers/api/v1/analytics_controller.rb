module Api
  module V1
    class AnalyticsController < BaseController
      def ai_analytics
        render_result vox_client.ai_analytics(params[:subject], params[:subject_id])
      end

      def custom_report
        render_result vox_client.custom_report(params[:subject], params[:subject_id])
      end

      def cosine_similarity
        render_result vox_client.cosine_similarity(params[:subject], params[:id1], params[:id2])
      end
    end
  end
end
