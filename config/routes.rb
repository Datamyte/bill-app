Rails.application.routes.draw do
  root "bills#index"
  
  resources :bills, only: [:index, :new, :create, :show]
  resources :products, only: [:index, :new, :create, :edit, :update, :destroy]
  
  get "search_customer", to: "bills#search_customer"
  get "customer_bill_details/:id", to: "bills#customer_bill_details", as: "customer_bill_details"
end
