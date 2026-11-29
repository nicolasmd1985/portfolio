module Admin
  class BaseController < ApplicationController
    before_action :set_noindex_header
    before_action :require_admin_login!

    helper_method :current_admin

    private

    def set_noindex_header
      response.set_header("X-Robots-Tag", "noindex, nofollow")
    end

    def current_admin
      @current_admin ||= AdminUser.find_by(id: session[:admin_user_id]) if session[:admin_user_id].present?
    end

    def require_admin_login!
      return if current_admin.present?

      if AdminUser.none?
        redirect_to admin_setup_path
      else
        redirect_to admin_login_path, alert: "Please sign in to access your private inbox."
      end
    end
  end
end
