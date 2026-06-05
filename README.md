# PlanTogether

PlanTogether is an offline-first collaborative event planning application for trips, weddings, parties, team outings, and corporate events.

This repository contains a production-ready Flutter foundation with clean architecture, local-first storage, and sync-ready boundaries for future backend integration.

## Table of Contents

1. Product Scope
2. System Goals and Quality Attributes
3. Technology Stack
4. High-Level Architecture
5. Folder Structure
6. Layer Responsibilities
7. Data Model and Local Database Design
8. State Management Design (Riverpod)
9. Navigation Design (GoRouter)
10. Feature Flows
11. Offline-First Strategy
12. Notifications Strategy
13. Theming and UI System
14. Analytics and KPIs
15. Security and Privacy
16. Performance and Scalability
17. Testing Strategy
18. Build and Run Guide
19. Known Limitations (Current Baseline)
20. Future Cloud Sync Architecture
21. Documentation Map

## 1. Product Scope

### Primary Objective

Help users plan events end-to-end with a single offline app experience.

### Core Domains

- Event management
- Member management
- Task planning and tracking
- Expense and budget monitoring
- Polling and group decisions
- Timeline visibility
- Notes and checklists
- Local document indexing and retrieval

### Platforms

- Android
- iOS
- Tablet form factors

## 2. System Goals and Quality Attributes

### Functional Goals

- Full local CRUD workflows for core entities
- Dashboard-first UX with quick planning insights
- Clear separation between UI, domain logic, and storage

### Non-Functional Goals

- Offline reliability by default
- Maintainable feature-based architecture
- Low refactor cost for future cloud sync
- Smooth UX with Material 3 and responsive layout

## 3. Technology Stack

- Flutter (UI framework)
- Dart (language)
- Riverpod (state management + dependency injection)
- GoRouter (declarative navigation)
- Hive (local database)
- SharedPreferences (settings)
- Path Provider (local file locations)
- flutter_local_notifications (local reminders)
- fl_chart (analytics charts)

## 4. High-Level Architecture

PlanTogether follows a Clean Architecture + Repository Pattern with feature-first organization.

```mermaid
flowchart LR
	UI[Presentation Layer\nScreens + Widgets + Controllers] --> DOMAIN[Domain Layer\nEntities + Repository Contracts]
	DOMAIN --> DATA[Data Layer\nRepository Implementations]
	DATA --> LOCAL[Local Data Sources\nHive + SharedPreferences + File Paths]
```

### Architectural Intent

- Presentation never talks directly to Hive.
- Domain contracts are stable and backend-agnostic.
- Data layer can add remote sources later with minimal UI/domain change.

## 5. Folder Structure

```text
lib/
	app/
		app.dart
		router.dart
		theme/
			app_theme.dart
	core/
		constants/
		providers/
		services/
		storage/
	features/
		dashboard/
		events/
			data/
			domain/
			presentation/
		tasks/
		budget/
		notes/
		settings/
		shared/
```

## 6. Layer Responsibilities

### Presentation Layer

- Builds screens and widgets.
- Holds UI state orchestration via Riverpod notifiers/providers.
- Performs validation and user interaction handling.

### Domain Layer

- Defines entities and enums.
- Defines repository interfaces.
- Encodes business metrics and pure calculations.

### Data Layer

- Implements repository contracts.
- Maps entities to local storage representations.
- Owns persistence mechanics and migration hooks.

### Core Layer

- Shared services, constants, bootstrap utilities.
- Storage and notification bootstrapping.
- App-level providers.

## 7. Data Model and Local Database Design

### Storage Strategy

- Hive box for primary planning graph.
- SharedPreferences for app preferences like theme mode.
- File paths stored as metadata for local documents and images.

### Box Names

- events_box_v1
- app_meta_box_v1

### Primary Aggregate

EventModel is the root aggregate and contains:

- Event metadata (name, type, dates, location, budget, cover image)
- Members
- Tasks
- Polls
- Expenses
- Notes
- Documents
- Milestones

### Entity Relationship View

```mermaid
classDiagram
	class EventModel {
		+String id
		+String name
		+EventType type
		+DateTime startDate
		+DateTime endDate
		+double budgetGoal
	}
	class EventMember
	class EventTask
	class EventPoll
	class EventExpense
	class EventNote
	class EventDocument
	class EventMilestone

	EventModel "1" *-- "many" EventMember
	EventModel "1" *-- "many" EventTask
	EventModel "1" *-- "many" EventPoll
	EventModel "1" *-- "many" EventExpense
	EventModel "1" *-- "many" EventNote
	EventModel "1" *-- "many" EventDocument
	EventModel "1" *-- "many" EventMilestone
```

### Migration Approach

- Versioned box names for breaking schema changes.
- Additive updates preferred first.
- Migration metadata persisted in app_meta_box_v1.

## 8. State Management Design (Riverpod)

### Dependency Providers

- Repository provider composition
- SharedPreferences provider
- Theme controller provider

### Feature Controllers

- EventListController for event graph CRUD and refresh
- Derived providers for active/archived events
- Derived analytics provider for KPI computation

### State Principles

- Use AsyncNotifier for async workflows and loading/error states.
- Keep business derivations in provider selectors when possible.
- Keep widgets declarative and provider-driven.

## 9. Navigation Design (GoRouter)

### Primary Routes

- /
- /events
- /events/new
- /events/:eventId/edit
- /tasks
- /budget
- /notes

### Navigation Flow

```mermaid
flowchart TD
	A[Dashboard] --> B[Events]
	A --> C[Tasks]
	A --> D[Budget]
	A --> E[Notes]
	B --> F[Create Event]
	B --> G[Edit Event]
```

## 10. Feature Flows

### Event Creation Flow

1. User opens Create Event screen.
2. Form validates required fields.
3. EventListController builds EventModel.
4. Repository persists event to Hive.
5. Providers refresh and UI updates.

### Event Archive Flow

1. User chooses Archive from event card menu.
2. Repository updates archivedAt timestamp.
3. Active/archived filters derive new lists.

### Note Creation Flow

1. User opens note sheet and selects event.
2. Title/body/type are captured.
3. Controller appends EventNote to aggregate.
4. Hive writes new aggregate snapshot.

### Budget Dashboard Flow

1. Analytics provider scans expenses across events.
2. Category totals and utilization are computed.
3. UI renders cards + pie chart + breakdown list.

## 11. Offline-First Strategy

### Design Rules

- Local write is source of truth in v1.
- No network dependency in core workflows.
- All domain actions execute without backend.

### Benefits

- Reliable in low/no connectivity scenarios.
- Faster interactions due to local reads/writes.
- Predictable behavior for single-device planning.

## 12. Notifications Strategy

- Local notifications initialized at startup.
- Reminder hooks exist for task deadlines and event reminders.
- Notification IDs are deterministic per reminder rule in future iterations.

## 13. Theming and UI System

- Material Design 3 enabled.
- Light and dark themes supported.
- Theme mode persisted with SharedPreferences.
- Shared app scaffold and reusable empty states across features.

## 14. Analytics and KPIs

Current derived metrics include:

- Active events count
- Task completion rate
- Budget utilization
- Total spend
- Upcoming deadlines
- Expense breakdown by category

Metric formulas:

- Task completion rate $= \frac{completed\ tasks}{total\ tasks}$
- Budget utilization $= \frac{total\ spent}{total\ budget}$

## 15. Security and Privacy

- No backend or cloud transmission in v1.
- Data remains on device-local storage.
- No account or auth layer in current baseline.

Planned hardening:

- Encrypted local storage for sensitive fields.
- Optional app lock/biometric gate.
- Backup/export controls.

## 16. Performance and Scalability

### Current Optimizations

- Local database reads from single aggregate box.
- Provider-based derivation to reduce imperative recalculation.
- Simple and fast startup path.

### Scaling Plan

- Split large event aggregates if required by data volume.
- Add lazy-loading strategies for heavy timelines/documents.
- Introduce background sync queue when remote is added.

## 17. Testing Strategy

### Current

- Widget smoke test validates app shell rendering.

### Recommended Next

- Unit tests for entity serialization/deserialization.
- Repository tests for Hive read/write edge cases.
- Provider tests for analytics derivations.
- Golden tests for dashboard and event cards.

## 18. Build and Run Guide

### Prerequisites

- Flutter SDK (stable)
- Android Studio / Xcode tooling
- Emulator or physical device

### Commands

1. flutter pub get
2. flutter analyze
3. flutter test
4. flutter run

### Android Note

coreLibraryDesugaring is enabled in app Gradle to support flutter_local_notifications requirements.

## 19. Known Limitations (Current Baseline)

- Poll voting UI is scaffold-level and not fully interactive yet.
- Member management has domain support and needs dedicated UI workflow screens.
- Document picker/preview integration is planned and partially represented in entity model.

## 20. Future Cloud Sync Architecture

Cloud sync will be introduced by extending the data layer, not by rewriting presentation/domain logic.

```mermaid
flowchart LR
	UI[Presentation] --> REPO[Repository]
	REPO --> LOCAL[Local Datasource]
	REPO --> REMOTE[Remote Datasource]
	REPO --> QUEUE[Sync Queue]
	QUEUE --> RESOLVER[Conflict Resolver]
```

### Sync Principles

- Client-generated UUIDs for all entities.
- Operation log for create/update/delete actions.
- Deterministic conflict policies per field type.
- Local-first UX with eventual sync.

## 21. Documentation Map

- Detailed product and architecture package: [docs/PRODUCT_AND_ARCHITECTURE.md](docs/PRODUCT_AND_ARCHITECTURE.md)
- Local schema details: [docs/LOCAL_DATABASE_SCHEMA.md](docs/LOCAL_DATABASE_SCHEMA.md)

## Quick Status

PlanTogether currently provides a strong offline baseline with clean separation of concerns, scalable architecture, and clear extension points for sync, richer collaboration, and enterprise-grade workflows.
