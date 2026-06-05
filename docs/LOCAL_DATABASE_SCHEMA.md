# PlanTogether Local Database Schema

## Storage
- Hive: feature entities
- SharedPreferences: app settings
- Path Provider: local file paths for documents and media

## Hive Boxes
- events_box_v1
- app_meta_box_v1

## EventModel Fields
- id: String (UUID)
- name: String
- description: String?
- type: EventType
- startDate: DateTime
- endDate: DateTime
- location: String?
- budgetGoal: double
- coverImagePath: String?
- createdAt: DateTime
- archivedAt: DateTime?
- members: List<EventMember>
- tasks: List<EventTask>
- polls: List<EventPoll>
- expenses: List<EventExpense>
- notes: List<EventNote>
- documents: List<EventDocument>
- milestones: List<EventMilestone>

## Relationship Rules
- One EventModel aggregates all child entities by id
- Child entities are embedded and versioned with parent event updates
- Referential ids are preserved for future sync mapping

## Versioning and Migration
- Box version suffix for breaking updates
- Background migration from vN to vN+1 on app bootstrap
- Metadata flags in app_meta_box_v1:
  - schema_version
  - migration_completed_at

## Future Remote Mapping
- Every entity has stable UUID
- Server sync uses same UUIDs to avoid reconciliation remapping
