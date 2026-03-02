Rails.application.config.vox_lab = ActiveSupport::OrderedOptions.new
Rails.application.config.vox_lab.api_url = ENV.fetch("VOX_LAB_API_URL", "https://api.vox-lab.com")
Rails.application.config.vox_lab.api_key = ENV.fetch("VOX_LAB_API_KEY", "")
