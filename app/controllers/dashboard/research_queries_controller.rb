module Dashboard
  class ResearchQueriesController < ApplicationController
    def index
      @queries = ResearchQuery.recent.limit(20)
    end
  end
end
