module Dashboard
  class GroupsController < ApplicationController
    def show
      @group = DiscoveredGroup.find(params[:id])
      @messages = @group.messages.by_engagement.limit(50)
      @members = @group.member_profiles.humans.limit(20)
      @top_reactions = Reaction.joins(:message)
                               .where(messages: { discovered_group: @group })
                               .group(:emoji)
                               .sum(:count)
                               .sort_by { |_, v| -v }
                               .first(10)
    end
  end
end
