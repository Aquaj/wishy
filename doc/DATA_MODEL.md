# DATA MODEL

Database schema and relationships for Wishy.

## Entity-Relationship Overview

```
User (optional)
  |
  | has_many (optional)
  |
Wishlist ----< has_many >---- Item ----< has_many >---- Claim
  |                            |
  | has_one                    | belongs_to
  |                            |
OwnershipToken              Wishlist
```

## Core Models

### User
Authenticated users who can own wishlists.

**Fields:**
- `id` (bigint, PK)
- `email` (string, unique, indexed)
- `password_digest` (string) - BCrypt hashed
- `name` (string, optional)
- `created_at` (datetime)
- `updated_at` (datetime)

**Associations:**
- `has_many :wishlists, dependent: :nullify`
- `has_many :claims, dependent: :nullify`

**Validations:**
- Email present, unique, valid format
- Password minimum 8 characters (on creation)

**Notes:**
- Generated via Rails 8 authentication generator
- No email confirmation for MVP
- Password reset via standard Rails mechanisms

---

### Wishlist
The core entity - a collection of items.

**Fields:**
- `id` (bigint, PK)
- `user_id` (bigint, FK, optional, indexed)
- `slug` (string, unique, indexed) - URL-friendly identifier
- `title` (string)
- `description` (text, optional)
- `password_digest` (string, optional) - For view protection
- `ownership_token_digest` (string) - BCrypt hashed token
- `items_count` (integer, default 0) - Counter cache
- `created_at` (datetime)
- `updated_at` (datetime)

**Associations:**
- `belongs_to :user, optional: true`
- `has_many :items, dependent: :destroy`
- `has_many :claims, through: :items`

**Validations:**
- Title present, length 1-200 characters
- Description max 2000 characters
- Slug present, unique, URL-safe format

**Indexes:**
- `slug` (unique)
- `user_id`
- `ownership_token_digest`

**Methods:**
- `generate_slug` - Create unique URL slug
- `generate_ownership_token` - Return plaintext token (before hashing)
- `verify_ownership_token(token)` - Check if token matches
- `password_protected?` - Returns true if password_digest present
- `verify_password(password)` - Check if password matches

**Notes:**
- Slug generation: `SecureRandom.urlsafe_base64(8)` + uniqueness check
- Ownership token: `SecureRandom.urlsafe_base64(32)` (displayed once)
- Anonymous wishlists have `user_id: nil`

---

### Item
Individual items within a wishlist.

**Fields:**
- `id` (bigint, PK)
- `wishlist_id` (bigint, FK, indexed)
- `name` (string)
- `description` (text, optional)
- `url` (string, optional) - Link to product page
- `price` (decimal, precision: 10, scale: 2, optional)
- `quantity` (integer, default 1)
- `priority` (enum: low, medium, high, optional)
- `position` (integer) - For manual ordering (future)
- `claims_count` (integer, default 0) - Counter cache
- `created_at` (datetime)
- `updated_at` (datetime)

**Associations:**
- `belongs_to :wishlist, counter_cache: true`
- `has_many :claims, dependent: :destroy`

**Validations:**
- Name present, length 1-200 characters
- Description max 1000 characters
- URL valid format (if present)
- Price positive (if present)
- Quantity positive integer

**Indexes:**
- `wishlist_id`
- `[wishlist_id, position]` (for future ordering)

**Scopes:**
- `by_priority` - Order by priority (high → medium → low → nil)
- `available` - Items with `claims_count < quantity`
- `fully_claimed` - Items with `claims_count >= quantity`

**Methods:**
- `available?` - Returns true if claims_count < quantity
- `fully_claimed?` - Returns true if claims_count >= quantity

---

### Claim
Represents someone claiming to purchase an item.

**Fields:**
- `id` (bigint, PK)
- `item_id` (bigint, FK, indexed)
- `user_id` (bigint, FK, optional, indexed) - If authenticated
- `session_id` (string, optional, indexed) - If anonymous
- `claimer_name` (string)
- `note` (text, optional)
- `created_at` (datetime)
- `updated_at` (datetime)

**Associations:**
- `belongs_to :item, counter_cache: true`
- `belongs_to :user, optional: true`
- `has_one :wishlist, through: :item`

**Validations:**
- Claimer name present, length 1-100 characters
- Note max 500 characters
- Either `user_id` or `session_id` must be present
- Validate quantity: item not fully claimed

**Indexes:**
- `item_id`
- `user_id`
- `session_id`
- `[item_id, created_at]` - For sorting claims

**Scopes:**
- `recent_first` - Order by created_at DESC
- `by_user(user)` - Claims by specific user
- `by_session(session_id)` - Claims by session

**Methods:**
- `editable_by?(user_or_session)` - Check if user/session can edit
- `anonymous?` - Returns true if session_id present
- `authenticated?` - Returns true if user_id present

**Notes:**
- Session ID from Rails session (encrypted, signed)
- Anonymous claims tied to browser session
- Authenticated users can claim from any device

---

## Database Indexes

### Performance-Critical Indexes
```sql
-- Wishlist lookups
CREATE UNIQUE INDEX index_wishlists_on_slug ON wishlists(slug);
CREATE INDEX index_wishlists_on_user_id ON wishlists(user_id);
CREATE INDEX index_wishlists_on_ownership_token_digest ON wishlists(ownership_token_digest);

-- Item lookups
CREATE INDEX index_items_on_wishlist_id ON items(wishlist_id);

-- Claim lookups
CREATE INDEX index_items_on_item_id ON claims(item_id);
CREATE INDEX index_claims_on_user_id ON claims(user_id);
CREATE INDEX index_claims_on_session_id ON claims(session_id);
```

## Security Considerations

### Token Storage
- **Ownership Token**: Never stored in plaintext
  - Hash with BCrypt before saving
  - Display plaintext only once at creation
  - No recovery mechanism

- **View Password**: Optional, hashed with BCrypt
  - Separate from ownership token
  - Can be changed by owner

### Session Security
- **Anonymous Claims**: Identified by secure session cookie
  - HttpOnly flag enabled
  - Secure flag in production
  - SameSite=Lax for CSRF protection

### Data Integrity
- **Foreign Key Constraints**: Enforce referential integrity
- **NOT NULL Constraints**: Required fields
- **Check Constraints**: Validate data ranges (price > 0, quantity > 0)

## Migration Strategy

### Initial Schema
All tables created in initial migration with proper indexes and constraints.

### Future Migrations
- Add columns with defaults for backward compatibility
- Backfill data before adding NOT NULL constraints
- Create indexes concurrently in production (`algorithm: :concurrently`)
- Test migrations on staging with production-like data

## Data Retention

### Anonymous Wishlists
- Keep indefinitely by default
- Future: Delete after 1 year of inactivity
- Background job for cleanup

### Deleted Wishlists
- Cascade delete items and claims
- Soft delete option (future) with `deleted_at` column

### User Accounts
- Hard delete on user request (GDPR compliance)
- Nullify `user_id` on wishlists (preserve data)
- Delete personal claims or anonymize

## Sample Data (Seeds)

```ruby
# Create sample user
user = User.create!(
  email: 'demo@example.com',
  password: 'password',
  name: 'Demo User'
)

# Create sample wishlist
wishlist = Wishlist.create!(
  user: user,
  title: 'Birthday Wishlist',
  description: 'Things I want for my birthday!'
)

# Create sample items
wishlist.items.create!(
  name: 'Wireless Headphones',
  description: 'Noise-canceling, over-ear',
  url: 'https://example.com/headphones',
  price: 199.99,
  priority: 'high'
)

# Create sample claim
wishlist.items.first.claims.create!(
  user: user,
  claimer_name: 'Friend',
  note: 'Already ordered!'
)
```

## Queries & Performance

### Common Queries

**Load wishlist with items and claims:**
```ruby
Wishlist.includes(items: :claims).find_by(slug: params[:slug])
```

**Find user's wishlists:**
```ruby
user.wishlists.includes(:items).order(created_at: :desc)
```

**Available items in wishlist:**
```ruby
wishlist.items.available.by_priority
```

**User's claims across all wishlists:**
```ruby
Claim.includes(item: :wishlist).by_user(user).recent_first
```

### N+1 Prevention
- Use `includes` for associations
- Use `counter_cache` for counts
- Avoid queries in views (use presenters/decorators)

### Query Optimization
- Add indexes based on production query patterns
- Monitor slow queries with query log
- Use `EXPLAIN ANALYZE` for complex queries
- Consider materialized views for reporting (future)
