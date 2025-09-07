class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  before_action :assign_comment_uuid
  before_action :assign_device_id

  private

  def assign_comment_uuid
    cookies.permanent[:comment_uuid] ||= SecureRandom.uuid
  end

  def assign_device_id
    cookies.permanent[:device_id] ||= SecureRandom.uuid
  end
end
