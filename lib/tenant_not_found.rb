class TenantNotFound < StandardError

  def initialize(msg = "No active store found for this subdomain.")
    super
  end

end
