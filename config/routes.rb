Rails.application.routes.draw do
  root "home#index"

  resources :stores, only: [:new, :create] do
    collection { get :check_subdomain }
  end

  # ─── Tenant-scoped routes (via subdomain) ───────────────────────
  constraints(TenantConstraint.new) do
    devise_for :users,
      controllers: {
        sessions:      "users/sessions",
        registrations: "users/registrations",
        passwords:     "users/passwords"
      }

    # Storefront
    scope module: "stores" do
      root "storefront#index", as: :storefront_root
    end

    # Store Admin (owner-only)
    namespace :admin do
      root "dashboard#index"

      resource :store_settings, only: [ :show, :edit, :update ]
    end

  end

  # ─── Super Admin (no subdomain) ─────────────────────────────────
  namespace :superadmin do
    root "dashboard#index"
    resources :stores
    resources :users
  end

end
