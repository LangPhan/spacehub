module Admin
  class UsersController < BaseController
    def index
      set_meta_tags(title: "Manage Users")
      @pagy, @users = pagy(User.order(created_at: :desc), limit: 15)
    end

    def update
      @user = User.find(params.expect(:id))
      new_role = params[:role].to_s

      if @user == current_user
        redirect_to admin_users_path, alert: "You cannot modify your own role."
        return
      end

      unless User.roles.key?(new_role)
        redirect_to admin_users_path, alert: "Invalid role specified."
        return
      end

      @user.update!(role: new_role)
      redirect_to admin_users_path, notice: "Updated #{@user.full_name} to #{new_role.humanize}."
    end
  end
end
