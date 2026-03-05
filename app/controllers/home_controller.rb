class HomeController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :resolve_tenant

  def index
    @total_stores    = Store.where(active: true).count
    @total_products = 0
    @total_orders = 0
    @featured_stores = Store.where(active: true).limit(6)
  end
end
