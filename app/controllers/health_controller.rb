class HealthController < ApplicationController
  def ping
    client = VoxLab::Client.new
    result = client.ping
    render json: { status: "ok", vox_lab: result }
  rescue => e
    render json: { status: "error", message: e.message }, status: :service_unavailable
  end
end
