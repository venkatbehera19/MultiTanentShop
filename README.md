
## 🏗️ Architecture

```
myshop.dev                    → Landing page (create a store)
fashion.myshop.dev            → Fashion Hub storefront
techgear.myshop.dev           → TechGear storefront
fashion.myshop.dev/admin      → Fashion Hub owner admin panel
```

### Multi-Tenancy Strategy
- **Subdomain-based** routing (`TenantConstraint`)
- `Current.store` thread-local storage isolates every query
- `TenantScoped` concern auto-applies `store_id` default scope on all models
- Devise user lookup is scoped per store — same email can exist on multiple stores

---

## 🔧 Tech Stack

| Layer         | Technology             |
|--------------|------------------------|
| Framework    | Ruby on Rails 7.1      |
| Database     | MongoDB via Mongoid 8  |
| Auth         | Devise (session-based) |
| Authorization| Pundit                 |
| Frontend     | ERB + Tailwind CSS     |
| Assets       | Importmap + Sprockets  |

---