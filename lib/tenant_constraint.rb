class TenantConstraint
  RESERVED = %w[www admin superadmin api app mail ftp smtp pop].freeze

  def matches?(request)
    subdomain = request.subdomain.presence

    return false if subdomain.nil?
    return false if RESERVED.include?(subdomain)
    Store.where(subdomain: subdomain, active: true).exists?
  end
end
