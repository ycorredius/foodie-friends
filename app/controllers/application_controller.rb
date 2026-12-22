class ApplicationController < ActionController::Base
  # Rails' default, declared here so it can't be lost by a config change. The
  # JSON API doesn't need it: it ignores cookies (see Api::V1::BaseController).
  protect_from_forgery with: :exception

  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
