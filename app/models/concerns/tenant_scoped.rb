module TenantScoped
  extend ActiveSupport::Concern

  included do
    field :store_id, type: BSON::ObjectId

    belongs_to :store

    validates :store_id, presence: true

    # All queries automatically filtered to Current.store
    default_scope -> {
      if Current.store.present?
        where(store_id: Current.store.id)
      else
        all
      end
    }

    scope :for_store, -> (store) { where(store_id: store.id) }
    before_create :assign_store

    private
    def assign_store
      if store_id.blank? && Current.store.present?
        self.store_id ||= Current.store.id
      end
    end
  end
end
