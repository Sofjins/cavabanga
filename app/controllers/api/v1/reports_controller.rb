module Api
  module V1
    class ReportsController < BaseController
      def create
        query = ResearchQuery.find(params[:research_query_id])
        report = query.analysis_reports.create!(
          report_type: params[:report_type],
          content: params[:content],
          data: params[:data]
        )
        render json: report, status: :created
      end
    end
  end
end
