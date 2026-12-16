# frozen_string_literal: true

return unless defined?(RecordingStudioApi)

RecordingStudioApi.configure do |config|
  config.rate_limit_oauth_enabled = false
  config.rate_limit_api_pre_auth_enabled = false
  config.rate_limit_api_enabled = false
  config.rate_limit_fail_closed = false
  # API 1.26 binds each API to one root type and removed
  # api_management_authorization_required. Comment tokens sit on page roots.
  # The folder is recorded under a page, so its token uses that same root.
  config.root_type = "Page"
  # No admin root in this dummy. Default ["AdminRoot"] would make AdminApi
  # declare an unregistered parent when CI eager-loads the model.
  config.admin_root_recordable_type_names = []
end
