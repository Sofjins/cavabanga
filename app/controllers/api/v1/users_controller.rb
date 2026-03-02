module Api
  module V1
    class UsersController < BaseController
      def profile
        render_result vox_client.user_profile(params[:id])
      end

      def compact
        render_result vox_client.user_compact(params[:id])
      end

      def activity_hourly
        render_result vox_client.user_activity_hourly(params[:id])
      end

      def activity_weekly
        render_result vox_client.user_activity_weekly(params[:id])
      end

      def activity_total
        render_result vox_client.user_activity_total(params[:id])
      end

      def language
        render_result vox_client.user_language(params[:id])
      end

      def gender
        render_result vox_client.user_gender(params[:id])
      end

      def locations
        render_result vox_client.user_locations(params[:id])
      end

      def report
        render_result vox_client.user_report(params[:id])
      end

      def lookup
        render_result vox_client.user_id_by_username(params[:username])
      end
    end
  end
end
