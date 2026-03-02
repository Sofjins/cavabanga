module Dashboard
  class AnalysesController < ApplicationController
    def show
      @query = ResearchQuery.find(params[:research_query_id])
      @content = Growth::ContentAnalyzer.new(@query).call
      @timing = Growth::TimingAnalyzer.new(@query).call
      @audience = Growth::AudienceAnalyzer.new(@query).call
    end
  end
end
