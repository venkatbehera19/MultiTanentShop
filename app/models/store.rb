class Store
  include Mongoid::Document
  include Mongoid::Timestamps

  # fields
  field :name, type: String
  field :subdomain, type: String
  field :description, type: String
  field :logo, type: String
  field :email, type: String
  field :phone, type: String
  field :currency, type: String, default: "USD"
  field :active, type: Boolean, default: true
  field :theme_color, type: String,  default: "#4F46E5"

  # Address
  field :address_line_1, type: String
  field :address_line_2, type: String
  field :city, type: String
  field :state, type: String
  field :zip, type: String
  field :country, type: String, default: "US"

  # Indexes
  index({ subdomain: 1 }, { unique: true })
  index({ active: 1 })

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :subdomain, presence: true,
                        uniqueness: true,
                        length: { minimum: 3, maximum: 63 },
                        format: {
                          with: /\A[a-z0-9][a-z0-9\-]*[a-z0-9]\z/,
                          message: "only lowercase letters, numbers, and hyphens (cannot start/end with hyphen)"
                        },
                        exclusion: {
                          in: %w[www admin superadmin api app mail ftp],
                          message: "%{value} is a reserved subdomain"
                        }
  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: true

  before_save :normalize_validation

  scope :active, -> { where(active: true)}
  scope :inactive, -> { where(active: false)}

  def full_url(host: Rails.application.config.app_host)
    "http://#{subdomain}.#{host}"
  end

  private

  def normalize_validation
    self.subdomain = subdomain.to_s.downcase.strip
  end

end
