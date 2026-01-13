# Race Day Planner

The Race Day Planner is a Rails web application designed for local school race days. It allows teachers to set up races, record results, and view race outcomes.

![Race Day Planner - All Races](docs/images/races-index.png)

## Features

### Students Management
- Add, update, and remove students from the system
- Students are ordered by last name, then first name
- Deleting a student also removes their race entries

### Race Management
- Create races with up to 8 lanes
- Assign students to lanes when creating a race
- Minimum of 2 students required per race
- Race state lifecycle: **Pending** → **Ready** → **Finished**

### Results Recording
- Record finishing places for each participant
- Support for ties with proper place skipping (e.g., two 1st places means next is 3rd)
- Validation ensures consecutive placing without gaps
- View results with medal indicators (🥇🥈🥉)



## Ruby Version

Ruby 3.3.1

## System Dependencies

- Rails 8.0
- PostgreSQL
- Tailwind CSS

### Tailwind Setup

Styling is provided predominantly through Tailwind CSS. To set up Tailwind, run:

```bash
./bin/rails tailwindcss:install
```

## Getting Started

### Database Setup

```bash
# Create and migrate the database
rails db:create
rails db:migrate
```

### Running the Application

```bash
# Start the development server with Tailwind CSS watching
./bin/dev
```

The application will be available at `http://localhost:3000`

## Running the Test Suite

Use the following commands to run the RSpec test suites:

```bash
# Run all tests
bundle exec rspec

# Run model tests
bundle exec rspec spec/models

# Run request tests
bundle exec rspec spec/requests

# Run system tests
bundle exec rspec spec/system

# Run system tests excluding JS tests (faster)
bundle exec rspec spec/system --tag '~js'
```

### Core System Tests

Tests relating to core system functionality have been tagged with `:system_criteria`. To run only these tests:

```bash
bundle exec rspec -t system_criteria -f documentation
```
## Race Placement Rules

1. **Consecutive places**: Places must start from 1 and be consecutive (1, 2, 3... not 1, 2, 4)
2. **Ties**: When students tie, the next place skips appropriately:
   - Two 1st places → next is 3rd (1, 1, 3)
   - Three 1st places → next is 4th (1, 1, 1, 4)
   - Ties in other positions follow the same rule (1, 2, 2, 4)

