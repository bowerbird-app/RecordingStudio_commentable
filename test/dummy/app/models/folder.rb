# frozen_string_literal: true

# Folder is a recordable that does NOT support comments.
# It demonstrates the negative case — visiting a folder's comment feed
# redirects away with an error.
class Folder < ApplicationRecord
	recording_studio_recordable(
		label: "Folder",
		plural_label: "Folders",
		root: false,
		allowed_parent_types: ["Page"]
	)

	RecordingStudio.enable_capability(:accessible, on: self) if defined?(RecordingStudioAccessible)
	RecordingStudio.enable_capability(:api_access_point, on: self) if defined?(RecordingStudioApi)
end
