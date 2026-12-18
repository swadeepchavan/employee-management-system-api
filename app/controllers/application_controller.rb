class ApplicationController < ActionController::API
  include ActionView::Rendering
  include Authentication
  include Authorization
end
