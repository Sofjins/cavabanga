module Dashboard
  class ReportsController < ApplicationController
    def index
      @reports = AnalysisReport.includes(:research_query).order(created_at: :desc).limit(50)
    end

    def show
      @report = AnalysisReport.find(params[:id])
    end
  end
end
