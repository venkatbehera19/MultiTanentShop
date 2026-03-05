class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include Pundit::Authorization
  before_action :resolve_tenant
  before_action :authenticate_user!, unless: :public_action?

  helper_method :current_store, :store_owner?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from TenantNotFound,             with: :tenant_not_found
  rescue_from Mongoid::Errors::DocumentNotFound, with: :record_not_found

  private
  # ── Tenant Resolution ──────────────────────────────────────────
  #
  # Runs on every request.
  # Extracts the subdomain and sets Current.store for the entire request.
  # If subdomain is blank or reserved → skips (main domain request)
  # If subdomain present but no store found → raises TenantNotFound
  #
  def resolve_tenant
    subdomain = request.subdomain.presence

    return if subdomain.blank?
    return if TenantConstraint::RESERVED.include?(subdomain)

    store = Store.find_by(subdomain: subdomain, active: true)
    store = Store.find_by(subdomain: subdomain, active: true)

    # Subdomain exists but no store found → show error page
    raise TenantNotFound unless store

    # Store found → set for this request
    @current_store  = store
    Current.store   = store
  end

  def current_store
    @current_store
  end

  def store_owner?
    current_user&.role == "owner" &&
      current_user&.store_id == current_store&.id
  end

  def require_store_owner!
    unless store_owner?
      redirect_to storefront_root_path, alert: "Not authorized."
    end
  end

  # ── Devise overrides ───────────────────────────────────────────
  #
  # Where to go after sign in — depends on user role
  #
  def after_sign_in_path_for(resource)
    if resource.role == "owner"
      admin_root_path
    else
      storefront_root_path
    end
  end

  #
  # Where to go after sign out
  #
  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end

  # ── Public actions ─────────────────────────────────────────────
  #
  # These actions do NOT require authentication.
  # authenticate_user! is skipped for these.
  #
  def public_action?
    return true if devise_controller?

    return true if controller_name == "storefront" &&
                   action_name == "index"

    return true if controller_name == "products" &&
                   %w[index show].include?(action_name)

    return true if controller_name == "categories" &&
                   %w[index show].include?(action_name)

    # Main domain landing page
    return true if controller_name == "home" &&
                   action_name == "index"

    # Store registration
    return true if controller_name == "stores" &&
                   %w[new create check_subdomain].include?(action_name)

    false
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back fallback_location: root_path
  end

  def tenant_not_found
    render "errors/tenant_not_found", status: :not_found
  end

  def record_not_found
    render "errors/not_found", status: :not_found
  end
end
