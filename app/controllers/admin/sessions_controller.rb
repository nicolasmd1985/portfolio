module Admin
  class SessionsController < BaseController
    skip_before_action :require_admin_login!

    MAX_LOGIN_ATTEMPTS = 5
    LOCKOUT_WINDOW = 15.minutes

    # GET /admin/setup (one-time admin account creation, permanently locked once 1 admin exists)
    def setup
      return redirect_to(admin_login_path) if AdminUser.exists?

      @admin = AdminUser.new(name: "Nicolas Mahecha")
    end

    # POST /admin/setup
    def create_setup
      return head(:not_found) if AdminUser.exists?

      @admin = AdminUser.new(setup_params)
      if @admin.save
        reset_session
        session[:admin_user_id] = @admin.id
        redirect_to admin_whatsapp_path, notice: "Admin account created. Registration is now permanently locked."
      else
        render :setup, status: :unprocessable_entity
      end
    end

    # GET /admin/login
    def new
      return redirect_to(admin_setup_path) if AdminUser.none?
      return redirect_to(admin_whatsapp_path) if current_admin.present?
    end

    # POST /admin/login
    def create
      return redirect_to(admin_setup_path) if AdminUser.none?

      cache_key = "admin_login_attempts:#{request.remote_ip}"
      attempts = Rails.cache.read(cache_key).to_i

      if attempts >= MAX_LOGIN_ATTEMPTS
        flash.now[:alert] = "Too many failed login attempts. Please wait 15 minutes and try again."
        return render :new, status: :too_many_requests
      end

      email = params[:email].to_s.strip.downcase
      admin = AdminUser.find_by(email: email)

      if admin&.authenticate(params[:password])
        Rails.cache.delete(cache_key)
        reset_session
        session[:admin_user_id] = admin.id
        redirect_to admin_whatsapp_path, notice: "Welcome back, #{admin.name}."
      else
        Rails.cache.write(cache_key, attempts + 1, expires_in: LOCKOUT_WINDOW)
        flash.now[:alert] = "Invalid email or password."
        render :new, status: :unprocessable_entity
      end
    end

    # DELETE /admin/logout
    def destroy
      reset_session
      redirect_to admin_login_path, notice: "Signed out successfully."
    end

    private

    def setup_params
      params.require(:admin_user).permit(:name, :email, :password, :password_confirmation)
    end
  end
end
