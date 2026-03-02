module Dashboard
  class ResearchQueriesController < ApplicationController
    def index
      @queries = ResearchQuery.recent.limit(20)
    end

    def new
      @query = ResearchQuery.new
    end

    def create
      @query = ResearchQuery.new(query_params)

      if @query.save
        ResearchPipelineJob.perform_later(@query.id)
        redirect_to dashboard_research_query_path(@query), notice: "Research started"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show
      @query = ResearchQuery.find(params[:id])
      @groups = @query.discovered_groups.by_engagement
    end

    private

    def query_params
      params.require(:research_query).permit(:topic)
    end
  end
end
