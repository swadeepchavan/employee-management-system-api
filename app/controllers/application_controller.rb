class ApplicationController < ActionController::API
  include ActionView::Rendering
  include Authentication
  include Authorization
  include Api::V1::ErrorHandler
end
