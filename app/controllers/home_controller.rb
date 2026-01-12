class HomeController < ApplicationController
  def index
    redirect_to bills_path
  end
end
