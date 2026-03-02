module Api
  module V1
    class GroupsController < BaseController
      def show
        render_result vox_client.group(params[:id])
      end

      def members
        render_result vox_client.group_members(params[:id])
      end

      def messages
        render_result vox_client.group_messages(params[:id])
      end
    end
  end
end
