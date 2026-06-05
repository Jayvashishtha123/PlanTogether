import 'dart:math';

enum EventType { trip, wedding, birthdayParty, corporateEvent, teamOuting, custom }
enum MemberRole { owner, organizer, member }
enum TaskPriority { low, medium, high }
enum TaskStatus { pending, inProgress, completed }
enum PollType { singleChoice, multipleChoice }
enum ExpenseCategory {
  travel,
  food,
  accommodation,
  entertainment,
  venue,
  shopping,
  miscellaneous,
}
enum NoteType { quickNote, checklist, meetingNote }
enum TimelineItemType { task, expense, poll, milestone }

class EventMember {
  const EventMember({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.profilePhotoPath,
  });

  final String id;
  final String name;
  final MemberRole role;
  final String? email;
  final String? phone;
  final String? profilePhotoPath;

  EventMember copyWith({
    String? id,
    String? name,
    MemberRole? role,
    String? email,
    String? phone,
    String? profilePhotoPath,
  }) {
    return EventMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'role': role.name,
    'email': email,
    'phone': phone,
    'profilePhotoPath': profilePhotoPath,
  };

  factory EventMember.fromMap(Map<String, dynamic> map) {
    return EventMember(
      id: map['id'] as String,
      name: map['name'] as String,
      role: _enumByName(MemberRole.values, map['role'] as String),
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      profilePhotoPath: map['profilePhotoPath'] as String?,
    );
  }
}

class EventTask {
  const EventTask({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.description,
    this.assignedMemberId,
    this.dueDate,
  });

  final String id;
  final String title;
  final String? description;
  final String? assignedMemberId;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;

  EventTask copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedMemberId,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return EventTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedMemberId: assignedMemberId ?? this.assignedMemberId,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'assignedMemberId': assignedMemberId,
    'dueDate': dueDate?.toIso8601String(),
    'priority': priority.name,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory EventTask.fromMap(Map<String, dynamic> map) {
    return EventTask(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      assignedMemberId: map['assignedMemberId'] as String?,
      dueDate: _dateOrNull(map['dueDate']),
      priority: _enumByName(TaskPriority.values, map['priority'] as String),
      status: _enumByName(TaskStatus.values, map['status'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

class PollOption {
  const PollOption({required this.id, required this.label, required this.voterIds});

  final String id;
  final String label;
  final List<String> voterIds;

  PollOption copyWith({String? id, String? label, List<String>? voterIds}) {
    return PollOption(
      id: id ?? this.id,
      label: label ?? this.label,
      voterIds: voterIds ?? this.voterIds,
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'label': label, 'voterIds': voterIds};

  factory PollOption.fromMap(Map<String, dynamic> map) {
    return PollOption(
      id: map['id'] as String,
      label: map['label'] as String,
      voterIds: (map['voterIds'] as List<dynamic>).cast<String>(),
    );
  }
}

class EventPoll {
  const EventPoll({
    required this.id,
    required this.title,
    required this.type,
    required this.options,
    required this.createdAt,
  });

  final String id;
  final String title;
  final PollType type;
  final List<PollOption> options;
  final DateTime createdAt;

  int get totalVotes => options.fold(0, (sum, option) => sum + option.voterIds.length);

  Map<String, double> percentages() {
    final total = max(totalVotes, 1);
    return {
      for (final option in options) option.id: option.voterIds.length / total,
    };
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'type': type.name,
    'options': options.map((item) => item.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory EventPoll.fromMap(Map<String, dynamic> map) {
    return EventPoll(
      id: map['id'] as String,
      title: map['title'] as String,
      type: _enumByName(PollType.values, map['type'] as String),
      options: (map['options'] as List<dynamic>)
          .cast<Map>()
          .map((item) => PollOption.fromMap(item.cast<String, dynamic>()))
          .toList(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

class EventExpense {
  const EventExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.paidByMemberId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final String paidByMemberId;
  final DateTime date;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category.name,
    'paidByMemberId': paidByMemberId,
    'date': date.toIso8601String(),
  };

  factory EventExpense.fromMap(Map<String, dynamic> map) {
    return EventExpense(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: _enumByName(ExpenseCategory.values, map['category'] as String),
      paidByMemberId: map['paidByMemberId'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }
}

class EventNote {
  const EventNote({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final NoteType type;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory EventNote.fromMap(Map<String, dynamic> map) {
    return EventNote(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: _enumByName(NoteType.values, map['type'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: _dateOrNull(map['updatedAt']),
    );
  }
}

class EventDocument {
  const EventDocument({
    required this.id,
    required this.name,
    required this.path,
    required this.mimeType,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String path;
  final String mimeType;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'path': path,
    'mimeType': mimeType,
    'createdAt': createdAt.toIso8601String(),
  };

  factory EventDocument.fromMap(Map<String, dynamic> map) {
    return EventDocument(
      id: map['id'] as String,
      name: map['name'] as String,
      path: map['path'] as String,
      mimeType: map['mimeType'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

class EventMilestone {
  const EventMilestone({
    required this.id,
    required this.title,
    required this.date,
  });

  final String id;
  final String title;
  final DateTime date;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
  };

  factory EventMilestone.fromMap(Map<String, dynamic> map) {
    return EventMilestone(
      id: map['id'] as String,
      title: map['title'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }
}

class EventModel {
  const EventModel({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.budgetGoal,
    required this.createdAt,
    this.description,
    this.location,
    this.coverImagePath,
    this.archivedAt,
    this.members = const [],
    this.tasks = const [],
    this.polls = const [],
    this.expenses = const [],
    this.notes = const [],
    this.documents = const [],
    this.milestones = const [],
  });

  final String id;
  final String name;
  final String? description;
  final EventType type;
  final DateTime startDate;
  final DateTime endDate;
  final String? location;
  final double budgetGoal;
  final String? coverImagePath;
  final DateTime createdAt;
  final DateTime? archivedAt;
  final List<EventMember> members;
  final List<EventTask> tasks;
  final List<EventPoll> polls;
  final List<EventExpense> expenses;
  final List<EventNote> notes;
  final List<EventDocument> documents;
  final List<EventMilestone> milestones;

  bool get isArchived => archivedAt != null;

  double get totalSpent => expenses.fold(0, (sum, item) => sum + item.amount);
  double get remainingBudget => budgetGoal - totalSpent;
  int get completedTasks =>
      tasks.where((task) => task.status == TaskStatus.completed).length;
  double get taskCompletionRate =>
      tasks.isEmpty ? 0 : completedTasks / tasks.length;

  EventModel copyWith({
    String? id,
    String? name,
    String? description,
    EventType? type,
    DateTime? startDate,
    DateTime? endDate,
    String? location,
    double? budgetGoal,
    String? coverImagePath,
    DateTime? createdAt,
    DateTime? archivedAt,
    List<EventMember>? members,
    List<EventTask>? tasks,
    List<EventPoll>? polls,
    List<EventExpense>? expenses,
    List<EventNote>? notes,
    List<EventDocument>? documents,
    List<EventMilestone>? milestones,
  }) {
    return EventModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      location: location ?? this.location,
      budgetGoal: budgetGoal ?? this.budgetGoal,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      members: members ?? this.members,
      tasks: tasks ?? this.tasks,
      polls: polls ?? this.polls,
      expenses: expenses ?? this.expenses,
      notes: notes ?? this.notes,
      documents: documents ?? this.documents,
      milestones: milestones ?? this.milestones,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'type': type.name,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'location': location,
    'budgetGoal': budgetGoal,
    'coverImagePath': coverImagePath,
    'createdAt': createdAt.toIso8601String(),
    'archivedAt': archivedAt?.toIso8601String(),
    'members': members.map((item) => item.toMap()).toList(),
    'tasks': tasks.map((item) => item.toMap()).toList(),
    'polls': polls.map((item) => item.toMap()).toList(),
    'expenses': expenses.map((item) => item.toMap()).toList(),
    'notes': notes.map((item) => item.toMap()).toList(),
    'documents': documents.map((item) => item.toMap()).toList(),
    'milestones': milestones.map((item) => item.toMap()).toList(),
  };

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      type: _enumByName(EventType.values, map['type'] as String),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      location: map['location'] as String?,
      budgetGoal: (map['budgetGoal'] as num).toDouble(),
      coverImagePath: map['coverImagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      archivedAt: _dateOrNull(map['archivedAt']),
      members: _listOfMap(map['members'])
          .map((item) => EventMember.fromMap(item))
          .toList(),
      tasks: _listOfMap(map['tasks']).map((item) => EventTask.fromMap(item)).toList(),
      polls: _listOfMap(map['polls']).map((item) => EventPoll.fromMap(item)).toList(),
      expenses: _listOfMap(map['expenses'])
          .map((item) => EventExpense.fromMap(item))
          .toList(),
      notes: _listOfMap(map['notes']).map((item) => EventNote.fromMap(item)).toList(),
      documents: _listOfMap(map['documents'])
          .map((item) => EventDocument.fromMap(item))
          .toList(),
      milestones: _listOfMap(map['milestones'])
          .map((item) => EventMilestone.fromMap(item))
          .toList(),
    );
  }
}

class GlobalAnalytics {
  const GlobalAnalytics({
    required this.totalEvents,
    required this.activeEvents,
    required this.archivedEvents,
    required this.totalTasks,
    required this.completedTasks,
    required this.totalSpent,
    required this.totalBudget,
    required this.upcomingDeadlines,
    required this.expenseBreakdown,
  });

  final int totalEvents;
  final int activeEvents;
  final int archivedEvents;
  final int totalTasks;
  final int completedTasks;
  final double totalSpent;
  final double totalBudget;
  final int upcomingDeadlines;
  final Map<ExpenseCategory, double> expenseBreakdown;

  double get taskCompletionRate => totalTasks == 0 ? 0 : completedTasks / totalTasks;
  double get budgetUtilization => totalBudget == 0 ? 0 : totalSpent / totalBudget;

  factory GlobalAnalytics.fromEvents(List<EventModel> events) {
    final allTasks = events.expand((event) => event.tasks).toList();
    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));

    final expenseBreakdown = <ExpenseCategory, double>{};
    for (final expense in events.expand((event) => event.expenses)) {
      expenseBreakdown.update(
        expense.category,
        (current) => current + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    return GlobalAnalytics(
      totalEvents: events.length,
      activeEvents: events.where((event) => !event.isArchived).length,
      archivedEvents: events.where((event) => event.isArchived).length,
      totalTasks: allTasks.length,
      completedTasks: allTasks
          .where((task) => task.status == TaskStatus.completed)
          .length,
      totalSpent: events.fold(0, (sum, event) => sum + event.totalSpent),
      totalBudget: events.fold(0, (sum, event) => sum + event.budgetGoal),
      upcomingDeadlines: allTasks
          .where((task) => task.dueDate != null)
          .where(
            (task) =>
                task.dueDate!.isAfter(now) && task.dueDate!.isBefore(nextWeek),
          )
          .length,
      expenseBreakdown: expenseBreakdown,
    );
  }
}

DateTime? _dateOrNull(dynamic value) {
  if (value == null) {
    return null;
  }
  return DateTime.parse(value as String);
}

List<Map<String, dynamic>> _listOfMap(dynamic value) {
  if (value == null) {
    return const [];
  }
  return (value as List<dynamic>)
      .cast<Map>()
      .map((item) => item.cast<String, dynamic>())
      .toList();
}

T _enumByName<T>(List<T> values, String raw) {
  return values.firstWhere((value) => value.toString().split('.').last == raw);
}
