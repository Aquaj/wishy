# ARCHITECTURE

Technical architecture and technology decisions for Wishy.

## Technology Stack

### Core Framework
- **Ruby Version**: 3.3.6 (see `.ruby-version`)
- **Rails Version**: 8.1 (latest stable)
- **Web Server**: Falcon (async Ruby web server)

### Frontend
- **JavaScript Framework**: Stimulus (minimal, unobtrusive)
- **Hotwire**: Turbo for SPA-like navigation and real-time updates
- **CSS**: SCSS with BEM methodology (no framework like Tailwind/Bootstrap)
- **CSS Reset**: Modern normalize/reset for consistent cross-browser styling

### Backend & Data
- **Database**: PostgreSQL (primary data store)
- **Caching**: Redis (session storage, fragment caching, job queue)
- **Background Jobs**: SolidQueue (Rails 8 default, backed by database)
- **Service Objects**: dry-rb ecosystem
  - `dry-validation` - Input validation
  - `dry-transaction` - Service objects and business logic
  - `dry-types` - Type coercion and constraints
  - `dry-monads` - Functional programming patterns (Result, Maybe)

### Authentication & Authorization
- **Authentication**: Rails 8 authentication generator (`has_secure_password`)
- **Authorization**: Custom logic (no Pundit/CanCanCan for MVP)
- **Session Store**: Redis-backed sessions

### Admin & Operations
- **Admin Interface**: Administrate (Rails admin dashboard)
- **Monitoring**: Ready for Sentry/New Relic integration (credentials configured later)
- **Email**:
  - **Development**: Mailhog in Docker container
  - **Production**: Dockerized SMTP server

### Development & Testing
- **Testing Framework**: RSpec with Capybara for feature tests
- **Test Data**: FactoryBot for fixtures
- **Code Coverage**: SimpleCov (90% minimum)
- **Code Style**: Standard Ruby (opinionated RuboCop config)
- **Version Control**: Git (GitHub)

### Deployment & Infrastructure
- **Containerization**: Docker & Docker Compose
  - **Local Development**: Docker Compose with hot-reloading
  - **Production**: Kamal (Rails deployment tool)
- **Hosting**: Self-hosted (VPS or cloud service)
- **SSL/TLS**: Let's Encrypt (automated certificate management)
- **CI/CD**: GitHub Actions (testing, linting, deployment)
- **Backup**: Regular PostgreSQL backups (automated via cron)

### Compliance & Standards
- **License**: MIT License (open source)
- **Data Protection**: GDPR-compliant (data retention, user deletion)
- **Accessibility**: WCAG 2.1 AA compliance
- **Localization**: I18n support (English first, extensible)

## Architecture Patterns

### MVC Structure
- **Models**: ActiveRecord with concerns for shared behavior
- **Controllers**: Thin controllers, delegate business logic to services
- **Views**: ERB templates with Hotwire Turbo Frames/Streams
- **Services**: dry-transaction for complex operations

### Service Object Pattern
```ruby
# Example: Creating a wishlist with ownership token
class Wishlists::Create < Dry::Transaction
  step :validate
  step :generate_token
  step :persist
  step :send_notifications
end
```

### Authentication Flow
1. Anonymous users can create wishlists (stored with session)
2. Wishlists have ownership tokens (SHA256, stored hashed)
3. Authenticated users can claim wishlists via token
4. Session-based authentication (no JWT for MVP)

### Privacy Model
- **Public by default**: Wishlists accessible via unique URL
- **Optional password**: Stored hashed, required to view
- **Ownership token**: Separate from view password, proves ownership

### Background Jobs
- Email notifications (claim created, wishlist shared)
- Cleanup tasks (delete old anonymous wishlists)
- Future: Export generation, webhook delivery

## Data Flow

### Creating a Wishlist
1. User submits form (anonymous or authenticated)
2. `Wishlists::Create` service validates input
3. Generate unique slug and ownership token
4. Hash ownership token, store wishlist
5. Return wishlist URL and plaintext token (one-time display)

### Claiming an Item
1. Viewer clicks "I'll get this"
2. Enter name and optional note
3. Create `Claim` record with session identifier
4. Broadcast Turbo Stream to update all viewers
5. (Future) Queue email notification job

### Viewing a Wishlist
1. Request wishlist by slug
2. Check if password-protected
3. Validate password (if required) or check session
4. Load wishlist with items and claims
5. Render Turbo Frame for dynamic updates

## Security Considerations

### Ownership Tokens
- Generate with `SecureRandom.urlsafe_base64(32)`
- Store hashed with `BCrypt` or `Argon2`
- Display once, no recovery mechanism
- Rate-limit token validation attempts

### Password Protection
- Hash with `BCrypt` (same as user passwords)
- Store in session after successful validation
- Independent from ownership token

### Anonymous Claims
- Identify claimers via secure session cookie
- Allow editing only if session matches
- Prevent claim hijacking with CSRF tokens

### Rate Limiting
- Throttle wishlist creation (prevent spam)
- Rate-limit password attempts
- Rate-limit token validation

## Performance Optimization

### Caching Strategy
- Fragment caching for wishlist items (expire on update)
- Russian Doll caching for nested partials
- Redis for session storage (fast lookups)
- HTTP caching headers for static assets

### Database Optimization
- Index on slug, ownership_token_digest
- Eager load associations (N+1 prevention)
- Use `counter_cache` for item counts
- Pagination for large wishlists (future)

### Asset Pipeline
- Propshaft for asset serving (Rails 8 default)
- CSS/JS minification in production
- Fingerprinted assets for cache busting
- Future: CDN for static assets

## Monitoring & Observability

### Logging
- Structured JSON logs (lograge)
- Log levels: debug (dev), info (prod)
- Sensitive data redaction (passwords, tokens)

### Error Tracking
- Ready for Sentry integration
- Capture exceptions with context
- User feedback mechanism

### Performance Monitoring
- Ready for New Relic/Scout APM
- Track slow queries and endpoints
- Monitor background job queue

## Scalability Considerations

### Horizontal Scaling (Future)
- Stateless app servers (sessions in Redis)
- Database connection pooling
- Read replicas for reporting
- CDN for static assets

### Vertical Scaling
- Optimize database queries first
- Add indexes as needed
- Tune Falcon/Puma workers
- Redis memory optimization

## Architecture Overview
