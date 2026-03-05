class User
  include Mongoid::Document
  include Mongoid::Timestamps
  include TenantScoped

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  ## Database authenticatable
  field :email,              type: String, default: ""
  field :encrypted_password, type: String, default: ""

  ## Recoverable
  field :reset_password_token,   type: String
  field :reset_password_sent_at, type: Time

  ## Rememberable
  field :remember_created_at, type: Time

  ## Trackable
  field :sign_in_count,      type: Integer, default: 0
  field :current_sign_in_at, type: Time
  field :last_sign_in_at,    type: Time
  field :current_sign_in_ip, type: String
  field :last_sign_in_ip,    type: String

  ## Confirmable
  # field :confirmation_token,   type: String
  # field :confirmed_at,         type: Time
  # field :confirmation_sent_at, type: Time
  # field :unconfirmed_email,    type: String # Only if using reconfirmable

  ## Lockable
  # field :failed_attempts, type: Integer, default: 0 # Only if lock strategy is :failed_attempts
  # field :unlock_token,    type: String # Only if unlock strategy is :email or :both
  # field :locked_at,       type: Time

  ## Custom fields
  field :first_name, type: String
  field :last_name,  type: String
  field :role,       type: String, default: "customer"
  field :active,     type: Boolean, default: true
  field :phone,      type: String
  field :avatar,     type: String


  ## Shiping address
  field :address_line_1, type: String
  field :address_line_2, type: String
  field :city,           type: String
  field :state,          type: String
  field :zip,            type: String
  field :country,        type: String

  ## indexes
  index({ email: 1, store_id: 1}, { unique: true })
  index({ role: 1 })
  index({ reset_password_token: 1 }, { sparse: true })


  ## Validations
  validates :first_name, presence: true
  validates :last_name,  presence: true
  validates :role,       inclusion: { in: %w[customer owner staff superadmin] }

  ## scopes
  scope :owners, -> { where(role: "owner") }
  scope :customers, -> { where(role: "customer") }
  scope :active, -> { where(active: true) }

  ## callback
  before_save :assign_store_from_current

  ## instance methods
  def full_name
    "#{first_name} #{last_name}".strip
  end

  def owner?
    role == "owner"
  end

  def customer?
    role == "customer"
  end

  def staff?
    role == "staff"
  end

  def superadmin?
    role == "superadmin"
  end

  def email_required?
    true
  end

  # Scope email uniqueness per store — same email can exist on different stores
  def self.find_for_authentication(conditions = {})
    store = Current.store
    return super unless store
    super(conditions.merge(store_id: store.id))
  end

  private
  def assign_store_from_current
    self.store ||= Current.store if store_id.blank? && Current.store.present?
  end
end
