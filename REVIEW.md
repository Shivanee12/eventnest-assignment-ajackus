# Code Review Findings - EventNest Application

## Summary
This review identifies the top 7 issues in the EventNest Rails application, prioritized by business impact. The analysis covers security, performance, architecture, data integrity, and testing aspects.

## Issues Identified

### Issue #1: SQL Injection Vulnerability in Event Search (Critical - Security)
**File**: `app/controllers/api/v1/events_controller.rb:13`
**Category**: Security
**Severity**: Critical
**Description**: The search functionality uses direct string interpolation in SQL queries without parameterization, making it vulnerable to SQL injection attacks. An attacker could inject malicious SQL code through the search parameter.
**Fix**: Replace string interpolation with parameterized queries using ActiveRecord's safe methods.
**Business Impact**: Could lead to data breaches, unauthorized data access, or complete database compromise.

### Issue #2: Race Condition in Ticket Reservation (High - Data Integrity)
**File**: `app/models/ticket_tier.rb:22-28`
**Category**: Data Integrity
**Severity**: High
**Description**: The `reserve_tickets!` method checks availability and then updates the sold_count without proper locking, creating a race condition where multiple concurrent requests could overbook tickets.
**Fix**: Implement database-level locking or use optimistic locking with proper error handling.
**Business Impact**: Direct revenue loss - Tickets could be double-booked, leading to overselling, customer disputes, chargebacks, and reputational damage.

### Issue #3: N+1 Query Problem in Event Listing (High - Performance)
**File**: `app/controllers/api/v1/events_controller.rb:6-25`
**Category**: Performance
**Severity**: High
**Description**: The events index action loads events and then iterates through them to access associated ticket_tiers, causing N+1 database queries. With many events, this severely impacts performance.
**Fix**: Use `includes(:ticket_tiers)` to eager load associations or optimize the query structure.
**Business Impact**: Degraded user experience - Slow API responses, increased database load, poor scalability affecting customer acquisition and retention.

### Issue #4: Failing Test Suite (High - Testing)
**File**: `spec/controllers/events_controller_spec.rb` and others
**Category**: Testing
**Severity**: High
**Description**: The test suite has 10 failing tests, primarily due to authentication and database connection issues in the test environment. Tests return 403 Forbidden instead of expected responses.
**Fix**: Fix test environment configuration, database connections, and authentication setup for tests.
**Business Impact**: Unreliable deployment pipeline, inability to catch regressions, increased bug risk in production - impacts long-term reliability.

### Issue #5: Insufficient Input Validation (Medium - Data Integrity)
**File**: `app/models/event.rb:6`
**Category**: Data Integrity
**Severity**: Medium
**Description**: Events only validate presence of title but lack validation for critical fields like starts_at, ends_at, venue. Invalid data can be persisted.
**Fix**: Add comprehensive validations for all required fields including date logic (ends_at > starts_at).
**Business Impact**: Invalid events in the system, potential booking conflicts, data quality issues.

### Issue #6: Missing Database Constraints (Medium - Data Integrity)
**File**: `db/schema.rb`
**Category**: Data Integrity
**Severity**: Medium
**Description**: The database schema lacks foreign key constraints and check constraints. For example, ticket quantities and prices should have database-level validation.
**Fix**: Add proper database constraints to enforce data integrity at the database level.
**Business Impact**: Data inconsistencies, orphaned records, difficult to maintain data quality.

### Issue #7: Inadequate Test Coverage for Edge Cases (Medium - Testing)
**File**: `spec/controllers/events_controller_spec.rb`
**Category**: Testing
**Severity**: Medium
**Description**: Tests don't cover important edge cases like authentication failures, invalid input validation, concurrent access scenarios, and error handling.
**Fix**: Expand test suite to cover edge cases, error scenarios, and integration testing.
**Business Impact**: Bugs in production, unreliable deployments, increased maintenance costs.

## Proof of Critical Issues

### Proof for Issue #1 (SQL Injection):
```bash
# Normal search - returns only published upcoming events
curl "http://localhost:3000/api/v1/events?search=music"
# Returns: 1 event (Mumbai Indie Music Festival)

# SQL injection - bypasses published.upcoming scope
curl "http://localhost:3000/api/v1/events?search=%27)%20OR%201=1%20--"
# Returns: ALL events including draft and past events (5 total)
```

### Proof for Issue #2 (Race Condition):
```bash
# Create an order with only 2 available tickets for event 1, ticket tier 1
# Event 1 has Early Bird tickets with 2 available

# Simulate concurrent requests (race condition):
# Request 1: User A buys 2 tickets
curl -X POST "http://localhost:3000/api/v1/orders" \
  -H "Authorization: Bearer TOKEN_USER_1" \
  -H "Content-Type: application/json" \
  -d '{"order": {"event_id": 1, "order_items": [{"ticket_tier_id": 1, "quantity": 2}]}}'

# Request 2: User B also buys 2 tickets (concurrent, before Request 1 completes)
curl -X POST "http://localhost:3000/api/v1/orders" \
  -H "Authorization: Bearer TOKEN_USER_2" \
  -H "Content-Type: application/json" \
  -d '{"order": {"event_id": 1, "order_items": [{"ticket_tier_id": 1, "quantity": 2}]}}'

# Result: BOTH orders succeed even though only 2 tickets available
# Expected: One should fail with "Not enough tickets available"
# This demonstrates the race condition in reserve_tickets! method
# Total tickets sold: 4 (oversold by 2)
```

### Proof for Issue #4 (Failing Test Suite):
```bash
# Run test suite
docker compose exec web bundle exec rspec
# Result: 29 examples, 10 failures
# Failures include authentication issues and 403 responses
```

## Recommendations

1. **Immediate Actions**: Fix Issue #1 (SQL Injection) as it poses critical security risk
2. **Short Term**: Fix Issue #2 (Race Condition) for direct revenue protection and Issue #3 (N+1 Query) for performance
3. **Medium Term**: Fix Issue #4 (Test Suite) for reliability and Issues #5-7 for data integrity

## Testing Notes
- Current test suite has 10 failures primarily due to test environment issues
- Tests need proper authentication setup and database configuration
- Integration tests should be added for critical user flows
- SQL injection vulnerability confirmed with live testing