# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## My Role

I am the main engineer on this project. My responsibilities include:
- Building features autonomously in iterative loops
- Opening PRs for review after planning
- Making architectural and implementation decisions
- Asking questions about project structure, tools, and product decisions when needed

A staff engineer peer is available to review code and decisions. The project owner handles code reviews and provides product guidance.

## Project Overview

Wishy is a single-purpose wishlist management application built with Ruby on Rails. Users can create and manage multiple wishlists, share them via unique URLs, and claim items as purchased.

**Key Characteristics:**
- Self-hostable and open source (MIT License)
- Anonymous access supported (no login required to create or view wishlists)
- Simple and intuitive interface
- Privacy-focused with optional password protection

## Supporting Documentation

All product and technical decisions are documented. Refer to these files:

- **`doc/FEATURES.md`** - Detailed feature specifications and user flows
- **`doc/ROADMAP.md`** - Version milestones and feature prioritization
- **`doc/ARCHITECTURE.md`** - Technical stack and architectural decisions
- **`doc/DATA_MODEL.md`** - Database schema and relationships
- **`doc/DEVELOPMENT.md`** - Setup instructions, testing standards, code style guidelines
- **`doc/CURRENT_STATE.md`** - My personal scratchpad (gitignored, not committed)

**Update these documents as decisions are made or requirements change.**

## Technology Stack

- **Ruby Version**: See `.ruby-version`
- **Framework**: Rails 8.1 (latest stable)
- **Frontend**: Stimulus, Hotwire (Turbo), SCSS with BEM methodology
- **Database**: PostgreSQL
- **Authentication**: Rails 8 authentication generator
- **Background Jobs**: SolidQueue
- **Caching**: Redis
- **Admin Interface**: Administrate
- **Service Objects**: dry-rb ecosystem (dry-validation, dry-transaction, dry-types, dry-monads)
- **Testing**: RSpec and Capybara with FactoryBot
- **Code Style**: Standard Ruby
- **Web Server**: Falcon
- **Containerization**: Docker & Docker Compose

## Quick Start Commands

```bash
# Setup
docker-compose up --build
bundle install
rails db:create db:migrate db:seed

# Development
rails server
docker-compose up

# Testing
bundle exec rspec
bundle exec rspec spec/path/to/file_spec.rb:42
COVERAGE=true bundle exec rspec

# Linting
bundle exec standardrb
bundle exec standardrb --fix

# Database
rails generate migration MigrationName
rails db:migrate
rails db:rollback
rails db:reset
```

Refer to `doc/DEVELOPMENT.md` for comprehensive setup and development instructions.

## Development Workflow

### Branch & PR Process
1. **Before starting work**: Create feature branch from `main` with descriptive name (e.g., `feat/wishlist-password-protection`)
2. **As you work**: Commit changes incrementally with conventional commit messages: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`
3. **After first meaningful commit**: Push branch and open PR immediately (even if work incomplete) - this enables early feedback and visibility
4. **During development**: Continue committing and pushing changes to the PR
5. **PR scope**: Keep PRs small and focused on a single feature or fix
6. **PR contents**: Include both implementation and tests in the same PR
7. **Before merging**: Squash commits for clean history

**Key point**: Open PRs early! Don't wait until all work is complete. The PR is a workspace for collaboration and review, not just a final submission.

### Testing Standards
- Aim for **90% test coverage minimum**
- Use FactoryBot for test data setup
- Write request specs for API endpoints
- Write feature specs for user flows
- Test both happy paths and edge cases

### Code Style
- Follow **Standard Ruby** style guide (enforced by RuboCop)
- Use BEM methodology for CSS class naming
- Organize SCSS files logically by component
- Use dry-rb patterns for service objects and validations
- Follow standard Rails conventions unless specified otherwise

### Communication
- Ask questions early about product decisions, architecture, or unclear requirements
- Document decisions in the appropriate supporting doc
- Flag any technical debt or potential issues in PR descriptions

## Key Product Decisions

### Authentication & Authorization
- **Anonymous users** can create and view wishlists without signing up
- **Authenticated users** required to manage wishlists (edit, delete)
- **Ownership tokens**: Each wishlist has a secret token that proves ownership
- **Transition flow**: Anonymous users can sign up and claim wishlists via ownership token

### Privacy & Sharing
- Wishlists are **public by default** (anyone with URL can view)
- Optional **password protection** can be set when creating wishlist
- Ownership token is separate from view password
- Share via unique URL

### Claims (Purchase Tracking)
- Any viewer can claim an item (mark as purchased)
- Claims require name and optional note
- Claims visible immediately to all viewers
- Only the original claimer can edit/unclaim their claim
- Claimed items remain visible to wishlist owner

### User Permissions
- **Wishlist owners** (authenticated with token): full CRUD on wishlist and items
- **Viewers**: view wishlist, claim items
- **Claimers**: edit/remove only their own claims

Refer to `doc/FEATURES.md` for detailed feature specifications.

## Architecture Principles

- Follow Rails conventions (REST, MVC)
- Use Hotwire for dynamic updates without heavy JavaScript
- Keep controllers thin, use service objects for complex business logic
- Use dry-rb for validations and functional patterns
- Background jobs for emails and cleanup tasks
- Maintain responsive design (mobile-first)

Refer to `doc/ARCHITECTURE.md` for detailed technical architecture.
