# Rails 8 Upgrade Guide

This guide will help you upgrade from Rails 7.1.3.3 to Rails 8.0.

## Prerequisites

- ✅ Ruby 3.3.1 (already compatible with Rails 8)
- ✅ PostgreSQL database
- ✅ All tests passing on Rails 7.1

## Step-by-Step Upgrade Process

### 1. Pre-Upgrade Checklist

Before starting the upgrade:

- [ ] Ensure all tests pass on Rails 7.1
- [ ] Commit all current changes to git
- [ ] Create a new branch: `git checkout -b upgrade-to-rails-8`
- [ ] Review Rails 8 release notes: https://edgeguides.rubyonrails.org/8_0_release_notes.html

### 2. Update Gemfile

Update the Rails version in your `Gemfile`:

```ruby
gem "rails", "~> 8.0.0"
```

### 3. Update Dependencies

Run bundle update to update Rails and its dependencies:

```bash
bundle update rails
```

This will update:
- Rails core gems (actionpack, activerecord, etc.)
- Dependencies that need updates for Rails 8 compatibility

### 4. Run Rails Upgrade Task

Rails 8 includes an upgrade task that will help automate some changes:

```bash
bin/rails app:update
```

This will:
- Update configuration files
- Show you diffs for files that need manual review
- Help you merge new defaults

**Important**: Review each diff carefully and merge only what makes sense for your app.

### 5. Update Configuration Defaults

In `config/application.rb`, update the defaults:

```ruby
config.load_defaults 8.0
```

### 6. Key Changes in Rails 8

#### 6.1 Active Record Changes
- **Composite Primary Keys**: Rails 8 has built-in support for composite primary keys
- **Query improvements**: Better query performance and new query methods
- **Database connection handling**: Improved connection pooling

#### 6.2 Action Mailer Changes
- **Delivery job**: Mail delivery now uses Active Job by default
- **Mail previews**: Enhanced mail preview functionality

#### 6.3 Action Cable Changes
- **WebSocket improvements**: Better WebSocket handling and connection management

#### 6.4 Asset Pipeline
- **Importmap**: Your app already uses importmap-rails, which is the recommended approach
- **Sprockets**: Still supported but importmap is preferred

#### 6.5 Security
- **CSRF protection**: Enhanced CSRF token handling
- **Content Security Policy**: Updated CSP defaults

### 7. Update Environment Files

The upgrade task will update your environment files, but here are key things to check:

#### Development (`config/environments/development.rb`)
- `config.enable_reloading` should be `true` (already set)
- Check for any deprecated configuration options

#### Production (`config/environments/production.rb`)
- Review caching configuration
- Check asset compilation settings
- Verify database connection pooling

### 8. Database Migrations

Rails 8 may require some database schema updates. After updating, run:

```bash
bin/rails db:migrate
```

If you encounter any issues, you may need to:

```bash
bin/rails db:schema:dump
bin/rails db:schema:load
```

### 9. Update JavaScript Dependencies

Your app uses importmap-rails, which is good. However, you may need to update:

- Turbo (already using turbo-rails)
- Stimulus (already using stimulus-rails)

Check if there are newer versions compatible with Rails 8:

```bash
bundle update turbo-rails stimulus-rails
```

### 10. Test the Application

After the upgrade:

1. **Start the server**:
   ```bash
   bin/rails server
   ```

2. **Run tests**:
   ```bash
   bin/rails test
   ```

3. **Check for deprecation warnings**:
   - Review logs for any deprecation warnings
   - Address them before they become errors in future versions

4. **Manual testing**:
   - Test all major features
   - Check JavaScript functionality (Turbo, Stimulus)
   - Verify database operations

### 11. Common Issues and Fixes

#### Issue: `config.load_defaults` error
**Fix**: Make sure you've updated to `config.load_defaults 8.0` in `config/application.rb`

#### Issue: Database connection errors
**Fix**: Check your `config/database.yml` - Rails 8 may have stricter connection requirements

#### Issue: Asset pipeline errors
**Fix**: Since you're using importmap, make sure `sprockets-rails` is still compatible or consider removing it if not needed

#### Issue: Action Cable errors
**Fix**: If using Action Cable, ensure Redis is properly configured (if needed)

#### Issue: Mail delivery errors
**Fix**: Check that Active Job is properly configured for mail delivery

### 12. Post-Upgrade Tasks

- [ ] Update any custom code that uses deprecated APIs
- [ ] Review and update any third-party gems for Rails 8 compatibility
- [ ] Update documentation
- [ ] Deploy to staging environment first
- [ ] Monitor error logs after deployment

### 13. Rollback Plan

If you encounter critical issues:

1. Revert to your previous branch:
   ```bash
   git checkout main  # or your previous branch
   ```

2. Restore Gemfile.lock:
   ```bash
   git checkout main -- Gemfile.lock
   bundle install
   ```

## Additional Resources

- [Rails 8 Release Notes](https://edgeguides.rubyonrails.org/8_0_release_notes.html)
- [Rails Upgrade Guide](https://guides.rubyonrails.org/upgrading_ruby_on_rails.html)
- [Rails 8 Blog Post](https://rubyonrails.org/2024/2/15/Rails-8-0-0)

## Notes

- Your app is relatively new with minimal custom code, so the upgrade should be straightforward
- Ruby 3.3.1 is fully compatible with Rails 8
- PostgreSQL is well-supported in Rails 8
- Your use of importmap-rails aligns with Rails 8's recommended approach

Good luck with your upgrade! 🚀
