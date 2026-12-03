# Rails mounts POST /rails/active_storage/direct_uploads for every app that loads
# Active Storage. Its controller does not inherit from ApplicationController, so
# it checks no sign-in: anyone could store files of any type and size on our
# storage through it. No form of this app uses direct uploads (files go through
# the app's own controllers), so the endpoint answers 404.
Rails.application.config.to_prepare do
  ActiveStorage::DirectUploadsController.before_action { head :not_found }
end
