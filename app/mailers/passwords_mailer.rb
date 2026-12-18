class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "【OTO LINK】パスワード再設定のご案内",
         to: user.email_address
  end
end