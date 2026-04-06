# Senior Software Assignment - RoR (AI-Assisted) - Instructions

## Overview

This document provides a structured breakdown of the Senior Software Assignment for the EventNest Rails application. The assignment involves code review, bug fixing, and feature implementation within 75-90 minutes.

### Assignment Details
- **Time**: 75–90 minutes
- **Tasks**: Code review, fix critical bug, build bookmark feature
- **Submission**: Repository URL, REVIEW.md, TERMINAL_LOG.md, screen recording
- **AI Tools**: Encouraged, conversations automatically captured

### Prerequisites
- Docker + Docker Compose (recommended), or Ruby 3.2+ and PostgreSQL 15+
- Repository created from template: https://github.com/ajackus/eventnest-assessment

## Task Breakdown

### Task 1: Code Review with Proof (25-30 min)

**Objective**: Identify and document the top 7 issues in the codebase, prioritized by business impact.

#### Subtasks:

1. **Setup and Initial Testing**
   - Clone repository and set up environment
   - Run `docker-compose up --build`
   - Execute `docker-compose exec web rails db:create db:migrate db:seed`
   - Run initial test suite: `docker-compose exec web bundle exec rspec`
   - Verify all tests pass

2. **Codebase Analysis**
   - Review models, controllers, routes, and configurations
   - Analyze security, performance, architecture, data integrity, and testing aspects
   - Identify potential vulnerabilities and issues

3. **Issue Identification and Prioritization**
   - Document top 7 issues by business impact
   - For each issue include:
     - File/line reference
     - Category (Security/Performance/Architecture/Data Integrity/Testing)
     - Severity (Critical/High/Medium/Low)
     - 2-3 sentence description
     - Recommended fix

4. **Bug Proof Creation**
   - Select at least 2 critical issues
   - Create curl commands demonstrating bugs in the running application
   - Capture responses showing the issues

5. **Documentation**
   - Create REVIEW.md with all findings
   - Include curl commands and responses for proof

#### Testing Details:
- **Initial Test Suite**: Ensure `bundle exec rspec` passes completely
- **API Testing**: Use curl commands to test endpoints for vulnerabilities
- **Bug Reproduction**: Demonstrate at least 2 issues with curl commands showing actual problems

#### Production-Level Review (After Completion):
Review the codebase analysis for:
- **Security**: SQL injection, authentication bypasses, authorization flaws
- **Performance**: N+1 queries, inefficient database operations, memory leaks
- **Architecture**: Proper separation of concerns, Rails conventions, scalability
- **Data Integrity**: Database constraints, validation logic, race conditions
- **Testing**: Test coverage, edge cases, integration tests

**Steps for Parallel Developer Review**:
1. Run security audit tools (e.g., brakeman)
2. Profile performance with rack-mini-profiler
3. Check code against Rails best practices
4. Review database schema and migrations
5. Analyze test coverage reports

**Documentation**: Update TERMINAL_LOG.md with setup commands, initial test output, and bug proof curl commands.

---

### Task 2: Fix the #1 Critical Issue (20-25 min)

**Objective**: Select and fix the most critical issue from Task 1, with comprehensive testing and proof.

#### Subtasks:

1. **Issue Selection**
   - Review REVIEW.md and select the #1 critical issue
   - Document rationale for selection

2. **Fix Implementation**
   - Implement the recommended fix
   - Ensure code follows Rails conventions
   - Test fix manually

3. **Test Development**
   - Write unit tests verifying the fix
   - Add integration tests if needed
   - Ensure all existing tests still pass

4. **Before/After Proof**
   - Run the same curl command from Task 1 showing the bug
   - Apply fix and run curl command again showing resolution
   - Capture both results

5. **Commit and Documentation**
   - Commit with clear message explaining the fix
   - Update TERMINAL_LOG.md with before/after proof

#### Testing Details:
- **Unit Tests**: Test the specific fix logic
- **Integration Tests**: Test full request/response cycle if applicable
- **Regression Tests**: Ensure existing functionality unaffected
- **Edge Cases**: Test boundary conditions and error scenarios
- **Curl Proof**: Same command showing bug before fix, success after fix

#### Production-Level Review (After Completion):
Review the fix for:
- **Correctness**: Does it actually resolve the issue?
- **Security**: Doesn't introduce new vulnerabilities
- **Performance**: No degradation in performance
- **Maintainability**: Clean, readable code following conventions
- **Testing**: Comprehensive test coverage for the fix

**Steps for Parallel Developer Review**:
1. Code review the fix implementation
2. Run security scans on changed code
3. Performance testing of affected endpoints
4. Review test quality and coverage
5. Manual testing of edge cases

**Documentation**: Update TERMINAL_LOG.md with fix commands, test output, and before/after curl proofs.

---

### Task 3: Build the Bookmark Feature (25-30 min)

**Objective**: Implement a complete Event Bookmark (Wishlist) feature with proper authorization and testing.

#### Subtasks:

1. **Model Creation**
   - Create Bookmark model with user_id and event_id
   - Add database-level uniqueness constraint (user + event)
   - Set up associations (belongs_to user, belongs_to event)

2. **API Endpoints Implementation**
   - `POST /api/v1/events/:event_id/bookmark` - Create bookmark
   - `DELETE /api/v1/events/:event_id/bookmark` - Remove bookmark
   - `GET /api/v1/bookmarks` - List user's bookmarks
   - Add bookmark count to event responses for organizers

3. **Authorization Implementation**
   - Only attendees can create/remove bookmarks
   - Only organizers can see bookmark counts on their events
   - Proper authentication and role checking

4. **Testing Implementation**
   - Model tests for uniqueness constraint
   - Controller tests for all endpoints
   - Authorization tests (attendees vs organizers)
   - Edge case tests (duplicates, unauthorized access)

5. **Feature Demonstration**
   - Create curl commands showing bookmark creation
   - Demonstrate duplicate rejection
   - Show bookmark listing
   - Run full test suite with new tests passing

#### Testing Details:
- **Model Tests**:
  - Uniqueness validation (database level)
  - Association tests
  - Edge cases (non-existent user/event)

- **Controller Tests**:
  - Successful bookmark creation
  - Duplicate bookmark rejection
  - Bookmark removal
  - Bookmark listing
  - Authorization failures

- **Integration Tests**:
  - Full API workflows
  - Authentication requirements
  - Role-based access control

- **Curl Demonstrations**:
  - Create bookmark: `POST /api/v1/events/1/bookmark`
  - Duplicate attempt: Same command showing error
  - List bookmarks: `GET /api/v1/bookmarks`
  - Organizer view: Event response showing bookmark count

#### Production-Level Review (After Completion):
Review the feature for:
- **Database Design**: Proper constraints and indexes
- **API Design**: RESTful conventions, proper HTTP status codes
- **Security**: Authorization properly implemented, no bypasses
- **Performance**: Efficient queries, no N+1 issues
- **Code Quality**: Clean controllers, proper error handling
- **Testing**: 100% coverage of happy paths and edge cases

**Steps for Parallel Developer Review**:
1. Review database schema and migrations
2. Test API endpoints manually
3. Code review for security and best practices
4. Run performance analysis on new queries
5. Review test coverage and quality

**Documentation**: Update TERMINAL_LOG.md with feature demo curl commands and final test suite results.

---

## Documentation Requirements

### TERMINAL_LOG.md Structure:
1. **Setup Commands and Output**
   - Docker build and database setup
   - Initial application startup

2. **Initial Test Suite Run**
   - `bundle exec rspec` output before changes

3. **Bug Proof**
   - Curl commands and responses for at least 2 issues

4. **Fix Proof**
   - Same curl commands showing before/after

5. **Feature Demo**
   - Curl commands demonstrating bookmark functionality

6. **Final Test Suite Run**
   - Complete test output with all tests passing

### REVIEW.md Structure:
- Issue #1: [Title]
  - File/Line: [reference]
  - Category: [Security/Performance/etc]
  - Severity: [Critical/High/Medium/Low]
  - Description: [2-3 sentences]
  - Fix: [recommended solution]
  - Proof: [curl command and response if applicable]

### Commit Messages:
- Use clear, descriptive messages explaining changes
- Example: "Fix SQL injection vulnerability in events search - add parameterized queries"

## Final Steps

1. **Screen Recording**: Record entire session with narration, terminal visible
2. **Repository Preparation**: Ensure full commit history, no squashed commits
3. **Submission**: Provide repository URL and recording link to recruitment contact

## Time Management

- **Task 1**: 25-30 minutes
- **Task 2**: 20-25 minutes  
- **Task 3**: 25-30 minutes
- **Buffer**: 5-10 minutes for documentation and final checks

If approaching 90 minutes, stop and document what was completed vs. planned next steps.

## Quality Assurance Checklist

After each task completion:
- [ ] Code follows Rails conventions
- [ ] No security vulnerabilities introduced
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Changes committed with clear messages
- [ ] Manual testing confirms functionality
- [ ] Performance impact assessed
- [ ] Code ready for AI tool review (Codex)</content>
<parameter name="filePath">/home/gs/Desktop/eventnest/eventnest-assignment-ajackus/instruction.md