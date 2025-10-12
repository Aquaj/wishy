# DEVELOPMENT

Development setup, workflows, and standards for Wishy.

## Prerequisites

### Required Software
- **Docker & Docker Compose** (primary development method)
- **Ruby 3.3.6** (if running natively, see `.ruby-version`)
- **PostgreSQL 18+** (if running natively)
- **Git**

### Optional Tools
- **rbenv** or **asdf** for Ruby version management

## Initial Setup

### Option 1: Docker (Recommended)

```bash
# Clone repository
git clone <repository-url>
cd wishy

# Build containers
docker-compose build

# Setup database
docker-compose run web rails db:create db:migrate db:seed

# Start all services
docker-compose up

# Access application at http://localhost:3000
```

### Option 2: Native Rails Setup

```bash
# Install Ruby (via rbenv/asdf)
rbenv install 3.3.6
rbenv local 3.3.6

# Install dependencies
bundle install

# Setup PostgreSQL (via Homebrew on macOS)
brew install postgresql@18
brew services start postgresql@18

# Configure database
cp config/database.yml.example config/database.yml
# Edit config/database.yml with your credentials

# Setup database
rails db:create db:migrate db:seed

# Start Rails server
rails server

# In separate terminals:
rails solid_queue:start
```

## Docker Services

### Service Overview
```yaml
services:
  web:       # Rails application (port 3000)
  postgres:  # PostgreSQL database (port 5432)
  mailhog:   # Email testing (port 8025 for UI)
```

### Useful Docker Commands

```bash
# Start services
docker-compose up

# Start in background
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f
docker-compose logs -f web

# Run Rails commands
docker-compose run web rails console
docker-compose run web rails db:migrate
docker-compose run web bundle exec rspec

# Rebuild after Gemfile changes
docker-compose build web

# Access Rails console
docker-compose run web rails console

# Access PostgreSQL
docker-compose exec postgres psql -U postgres -d wishy_development

# View emails in browser
open http://localhost:8025
```

## Development Workflow

### Daily Workflow

```bash
# 1. Pull latest changes
git pull origin main

# 2. Update dependencies (if Gemfile changed)
bundle install
# Or with Docker:
docker-compose build web

# 3. Run migrations (if any)
rails db:migrate
# Or with Docker:
docker-compose run web rails db:migrate

# 4. Start development server
rails server
# Or with Docker:
docker-compose up

# 5. Run tests before committing
bundle exec rspec
bundle exec standardrb

# 6. Make changes, commit with conventional commits
git add .
git commit -m "feat: add wishlist password protection"

# 7. Push and open PR
git push origin feature/wishlist-password-protection
```

### Creating a Feature

```bash
# 1. Create feature branch from main
git checkout main
git pull origin main
git checkout -b feat/feature-name

# 2. Implement feature with tests
# - Write failing test first (TDD)
# - Implement feature
# - Ensure test passes
# - Refactor

# 3. Run full test suite
bundle exec rspec
COVERAGE=true bundle exec rspec  # Check coverage

# 4. Run linter
bundle exec standardrb
bundle exec standardrb --fix  # Auto-fix issues

# 5. Commit with conventional message
git add .
git commit -m "feat: add feature description"

# 6. Push and open PR
git push origin feat/feature-name
# Open PR on GitHub with description and screenshots
```

## Testing Standards

### Test Coverage
- **Minimum**: 90% overall coverage
- **Models**: 100% coverage expected
- **Controllers/Requests**: 90%+ coverage
- **Features**: Cover critical user flows

### Testing Tools
- **RSpec**: Test framework
- **FactoryBot**: Test data generation
- **Capybara**: Feature testing (browser simulation)
- **SimpleCov**: Coverage reporting
- **Database Cleaner**: Clean test database between runs

### Test Structure

```ruby
# spec/models/wishlist_spec.rb
require 'rails_helper'

RSpec.describe Wishlist, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:items) }
  end

  describe '#generate_slug' do
    it 'generates a unique slug' do
      wishlist = create(:wishlist)
      expect(wishlist.slug).to be_present
      expect(wishlist.slug).to match(/\A[a-zA-Z0-9_-]+\z/)
    end
  end
end
```

### Running Tests

```bash
# Run all tests
bundle exec rspec

# Run specific file
bundle exec rspec spec/models/wishlist_spec.rb

# Run specific test by line
bundle exec rspec spec/models/wishlist_spec.rb:42

# Run with coverage report
COVERAGE=true bundle exec rspec
open coverage/index.html

# Run only failures
bundle exec rspec --only-failures

# Run tests matching pattern
bundle exec rspec --tag focus
```

### Test Types

**Model Specs** (`spec/models/`):
- Validations
- Associations
- Scopes
- Instance methods
- Class methods

**Request Specs** (`spec/requests/`):
- API endpoints
- HTTP responses
- JSON responses
- Authentication/authorization

**Feature Specs** (`spec/features/`):
- End-to-end user flows
- Browser interactions
- JavaScript behavior (if any)

**Service Specs** (`spec/services/`):
- Business logic
- dry-transaction steps
- Error handling

## Code Style

### Standard Ruby
- **Tool**: `standardrb` (opinionated RuboCop config)
- **Philosophy**: Don't argue about style, just use Standard
- **Config**: Minimal `.standard.yml` if needed

### Running Linter

```bash
# Check for violations
bundle exec standardrb

# Auto-fix violations
bundle exec standardrb --fix

# Check specific files
bundle exec standardrb app/models/wishlist.rb
```

### Style Guidelines

**Ruby:**
- Use 2-space indentation
- Prefer double quotes for strings
- Use trailing commas in multi-line arrays/hashes
- Avoid single-line `if` for complex conditions
- Use `unless` only for simple negations

**SCSS:**
- Use BEM methodology (Block Element Modifier)
- Nest selectors max 3 levels deep
- Variables for colors, spacing, breakpoints
- Mobile-first media queries

**Example BEM:**
```scss
// Block
.wishlist {
  padding: 1rem;

  // Element
  &__title {
    font-size: 2rem;
  }

  // Modifier
  &--featured {
    background-color: $highlight-color;
  }
}
```

## Database Management

### Migrations

```bash
# Generate migration
rails generate migration AddPasswordToWishlists password_digest:string

# Run migrations
rails db:migrate

# Rollback last migration
rails db:rollback

# Rollback multiple migrations
rails db:rollback STEP=3

# Reset database (drop, create, migrate, seed)
rails db:reset

# View migration status
rails db:migrate:status
```

### Seeds

```bash
# Run seeds
rails db:seed

# Reset and seed
rails db:reset

# Edit seeds file
open db/seeds.rb
```

### Console

```bash
# Open Rails console
rails console

# Or with Docker
docker-compose run web rails console

# Useful console commands
> Wishlist.count
> User.last
> Wishlist.includes(items: :claims).find_by(slug: 'abc123')
> Rails.cache.clear
```

## Background Jobs

### SolidQueue

```bash
# Start worker (if not using Procfile)
bundle exec rake solid_queue:start

# Monitor queue
rails console
> SolidQueue::Job.count
> SolidQueue::Job.where(queue: 'default')

# Manually enqueue job
> WelcomeEmailJob.perform_later(user)
```

## Debugging

### Debug Tools
- **`debugger`**: Drop into debugger (Rails 8 default)
- **`puts`**: Quick output (avoid in production)
- **Rails logger**: `Rails.logger.info "message"`

### Logging

```bash
# View development logs
tail -f log/development.log

# With Docker
docker-compose logs -f web

# Clear logs
rake log:clear
```

### Email Testing

```bash
# View emails in Mailhog UI
open http://localhost:8025

# All development emails captured by Mailhog
# Check UI for sent emails during testing
```

## Git Workflow

### Conventional Commits

Format: `<type>(<scope>): <subject>`

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `docs`: Documentation changes
- `chore`: Maintenance tasks (dependencies, config)
- `style`: Code style changes (formatting, no logic change)

**Examples:**
```bash
git commit -m "feat(wishlist): add password protection"
git commit -m "fix(claims): prevent duplicate claims"
git commit -m "refactor(services): extract wishlist creation logic"
git commit -m "test(models): add wishlist validation specs"
git commit -m "docs: update setup instructions"
git commit -m "chore: upgrade Rails to 8.1"
```

### Branch Naming

- `feat/feature-name` - New features
- `fix/bug-description` - Bug fixes
- `refactor/what-changed` - Refactoring
- `test/what-testing` - Test improvements
- `docs/what-documenting` - Documentation

**Examples:**
- `feat/wishlist-password-protection`
- `fix/claim-duplicate-prevention`
- `refactor/extract-wishlist-service`
- `test/improve-model-coverage`

### PR Process

1. **Create branch from main**
2. **Implement feature with tests**
3. **Ensure tests pass and coverage meets threshold**
4. **Run linter and fix violations**
5. **Commit with conventional messages**
6. **Push branch and open PR**
7. **Add description, screenshots, testing notes**
8. **Wait for review**
9. **Address feedback**
10. **Squash and merge when approved**

## Troubleshooting

### Common Issues

**Issue: `bundle install` fails**
```bash
# Solution: Update bundler
gem install bundler
bundle update --bundler
```

**Issue: Database connection error**
```bash
# Solution: Ensure PostgreSQL is running
# Docker: docker-compose up postgres
# Native: brew services start postgresql@16
```

**Issue: Port already in use**
```bash
# Solution: Kill process on port 3000
lsof -ti:3000 | xargs kill -9
```

**Issue: Stale Docker volumes**
```bash
# Solution: Remove volumes and rebuild
docker-compose down -v
docker-compose up --build
```

## Performance Monitoring

### Development Profiling

```bash
# Use rack-mini-profiler in development
# Access app with ?pp=profile-memory, ?pp=flamegraph

# Benchmark code
require 'benchmark'
Benchmark.measure { Wishlist.includes(:items).all }
```

### Database Query Analysis

```sql
-- In psql console
EXPLAIN ANALYZE SELECT * FROM wishlists WHERE slug = 'abc123';
```

## Resources

### Documentation
- Rails Guides: https://guides.rubyonrails.org
- Rails API: https://api.rubyonrails.org
- dry-rb: https://dry-rb.org
- RSpec: https://rspec.info

### Tools
- Standard Ruby: https://github.com/standardrb/standard
- FactoryBot: https://github.com/thoughtbot/factory_bot
- Capybara: https://github.com/teamcapybara/capybara
