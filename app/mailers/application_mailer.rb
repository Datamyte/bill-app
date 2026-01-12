class ApplicationMailer < ActionMailer::Base
  default from: "billing@myapp.local"
  layout "mailer"
end
