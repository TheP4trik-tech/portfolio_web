class ApplicationController < ActionController::Base
  # Note: no `allow_browser versions: :modern`. This is a public business site,
  # so customers on older phones and browsers must be able to see it too.

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
