# PlanTogether Product and Architecture Bundle

## 1) Product Requirements Document (PRD)

### Product Name
PlanTogether

### Problem Statement
Groups planning trips, weddings, and team events struggle with fragmented tools for tasks, budgeting, voting, notes, and shared files. PlanTogether unifies these workflows into one offline-first mobile experience.

### Target Users
- Friends planning trips and parties
- Families planning celebrations and reunions
- Couples planning weddings
- Teams planning outings and corporate events

### Goals
- Provide end-to-end event planning with no internet dependency
- Keep all user data on-device by default
- Offer high-clarity dashboards for execution and accountability
- Support future sync without rewriting feature logic

### Non-Goals (Initial Release)
- Real-time cloud collaboration
- Web backend and remote auth
- Cross-device synchronization

### Success Metrics
- Event creation completion rate
- Weekly active planners per device
- Task completion rate per event
- Budget variance reduction

### Functional Requirements
- Event CRUD + archive
- Member CRUD by role
- Task CRUD with assignment, due date, priority, status, completion stats
- Poll CRUD with single/multi choice and vote percentages
- Expense CRUD with category analytics
- Budget dashboard and summaries
- Timeline across tasks/expenses/polls/milestones
- Notes with markdown text and search
- Local documents metadata, file paths, preview hooks, delete
- Local notifications for deadlines and budget alerts

### Quality Attributes
- Offline-only by design
- Fast startup under 2 seconds on mid-tier phones
- Smooth 60fps interactions for lists and dashboards
- Modular architecture with testable domain/repository layers

---

## 2) Complete User Stories

### Event Management
- As a planner, I want to create an event with dates, type, and budget so I can centralize planning.
- As an organizer, I want to archive finished events so active events stay focused.

### Member Management
- As an owner, I want to add members with roles so responsibilities are clear.
- As an organizer, I want to edit member contact details so communication is easy.

### Task Management
- As a planner, I want to assign tasks with due dates and priorities so work is trackable.
- As a member, I want to mark tasks completed so progress is visible.

### Polls and Voting
- As a group, we want to vote on options so decisions are transparent.
- As an organizer, I want percentage results to quickly decide outcomes.

### Expense and Budget
- As a planner, I want to log expenses by category so spending is visible.
- As an owner, I want budget utilization alerts so we do not overspend.

### Notes and Documents
- As a planner, I want quick markdown notes for meetings and checklists.
- As an organizer, I want to attach local files for contracts and itineraries.

### Dashboard and Timeline
- As a planner, I want one dashboard with KPIs and upcoming deadlines.
- As a member, I want a timeline view to see what happens next.

---

## 3) Local Database Schema

Storage stack:
- Hive boxes for feature data
- SharedPreferences for app-level settings
- Path Provider for files and documents

### Hive Boxes
- events_box_v1
- app_meta_box_v1

### Entity Graph
- EventModel
  - members[] EventMember
  - tasks[] EventTask
  - polls[] EventPoll
  - expenses[] EventExpense
  - notes[] EventNote
  - documents[] EventDocument
  - milestones[] EventMilestone

### Primary keys
- EventModel.id (UUID)
- Nested entities use UUID ids for local uniqueness and future sync mapping

### Migration Strategy
- Box names are versioned (for example events_box_v1)
- Introduce additive schema updates first
- For breaking changes:
  - create new versioned box
  - migrate on startup in background
  - write migration marker in app_meta_box_v1
- Keep repository contracts stable while adapting mappers

---

## 4) Flutter Folder Structure

```text
lib/
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
  core/
    constants/
      hive_boxes.dart
    providers/
      shared_preferences_provider.dart
    services/
      local_notification_service.dart
    storage/
      hive_service.dart
  features/
    dashboard/
      presentation/screens/
    events/
      data/datasources/
      data/repositories/
      domain/entities/
      domain/repositories/
      presentation/providers/
      presentation/screens/
    tasks/
      presentation/screens/
    budget/
      presentation/screens/
    notes/
      presentation/screens/
    settings/
      presentation/providers/
    shared/
      presentation/widgets/
```

---

## 5) State Management Architecture (Riverpod)

- Infrastructure providers:
  - Hive service singleton
  - SharedPreferences provider
- Feature providers:
  - eventRepositoryProvider
  - eventListControllerProvider (AsyncNotifier)
  - activeEventsProvider / archivedEventsProvider
  - analyticsProvider
- Settings providers:
  - themeModeControllerProvider + themeModeProvider

Pattern:
- UI reads provider state
- Controllers mutate via repository
- Repository uses local datasource
- Datasource writes to Hive

---

## 6) UI Wireframes

### Dashboard
```text
+--------------------------------------------------+
| PlanTogether                                     |
| [Hero: Event Command Center + Create Event]      |
| [KPI] [KPI]                                      |
| [KPI] [KPI]                                      |
| Upcoming Timeline                                |
|  - Event A (dates, tasks)                        |
|  - Event B                                       |
+--------------------------------------------------+
| Dashboard | Events | Tasks | Budget | Notes      |
+--------------------------------------------------+
```

### Events
```text
+--------------------------------------------------+
| Events                                            |
| [Active] [Archived]                              |
| [Event Card: type, dates, budget progress]       |
| [Event Card]                                     |
|                                     [+ New Event] |
+--------------------------------------------------+
```

### Budget
```text
+--------------------------------------------------+
| Budget Dashboard                                 |
| Goal | Spent | Remaining | Utilization           |
| [Pie Chart by Category]                          |
| Category list                                    |
+--------------------------------------------------+
```

---

## 7) Navigation Flow

```mermaid
flowchart TD
  A[Dashboard] --> B[Events]
  A --> C[Tasks]
  A --> D[Budget]
  A --> E[Notes]
  B --> F[Create Event]
  B --> G[Edit Event]
  B --> H[Archive or Delete Event]
```

---

## 8) Development Roadmap

### Phase 1 (Current MVP Foundation)
- App shell, router, theming
- Offline event data model and repositories
- Dashboard + events + tasks + budget + notes base views

### Phase 2
- Dedicated member management UI
- Poll creation/voting workflows
- Expense splitting and settlement matrix
- Document picker and local preview

### Phase 3
- Enhanced analytics and monthly trends
- Rich markdown editor + checklist interactions
- Background reminder scheduling

### Phase 4
- Sync-ready adapters and conflict strategy
- Import/export snapshots
- Multi-device sync launch

---

## 9) MVP Scope

In scope:
- Offline-only app shell
- Event CRUD + archive
- Task and expense visibility
- Notes creation and search
- Budget analytics overview
- Theme mode persistence

Out of scope (MVP):
- Cloud account system
- Real-time collaboration
- Push notifications from server

---

## 10) Future Cloud Sync Architecture

### Core principle
Keep domain and repository interfaces stable. Add remote datasource later and compose sync in repository orchestration.

### Planned layers
- Domain remains unchanged
- Data layer adds:
  - RemoteDatasource
  - SyncQueue (pending operations)
  - ConflictResolver
- Repository becomes dual-source:
  - Local read-through cache
  - Background sync upload/download

### Sync strategy
- Operation log with timestamps and client-generated UUIDs
- Last-write-wins default for scalar fields
- Merge strategy for list entities (tasks/expenses/notes) by id
- Soft-delete tombstones to prevent ghost reappearing

### Candidate backends (future)
- Firebase (Firestore + Storage)
- Supabase
- Custom backend

No UI/business refactor required beyond introducing sync status indicators and auth entry points.
