class CropTaskModel {
  const CropTaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.dueLabel = '',
    this.isAiGenerated = false,
  });

  final String id;
  final String title;
  final bool isCompleted;
  final String dueLabel;
  final bool isAiGenerated;

  CropTaskModel copyWith({bool? isCompleted}) => CropTaskModel(
        id: id,
        title: title,
        isCompleted: isCompleted ?? this.isCompleted,
        dueLabel: dueLabel,
        isAiGenerated: isAiGenerated,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
        'dueLabel': dueLabel,
        'isAiGenerated': isAiGenerated,
      };

  factory CropTaskModel.fromJson(Map<String, dynamic> json) => CropTaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
        dueLabel: json['dueLabel'] as String? ?? '',
        isAiGenerated: json['isAiGenerated'] as bool? ?? false,
      );
}

class GardenNoteModel {
  const GardenNoteModel({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GardenNoteModel.fromJson(Map<String, dynamic> json) =>
      GardenNoteModel(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class GardenJournalModel {
  const GardenJournalModel({
    required this.parcelId,
    required this.cropName,
    required this.tasks,
    required this.recommendations,
    this.notes = const [],
    required this.photoLabels,
    this.photoData = const [],
    this.tasksGeneratedOn,
  });

  final String parcelId;
  final String cropName;
  final List<CropTaskModel> tasks;
  final List<String> recommendations;
  final List<GardenNoteModel> notes;
  final List<String> photoLabels;
  final List<String> photoData;
  final DateTime? tasksGeneratedOn;

  GardenJournalModel copyWith({
    String? cropName,
    List<CropTaskModel>? tasks,
    List<String>? recommendations,
    List<GardenNoteModel>? notes,
    List<String>? photoLabels,
    List<String>? photoData,
    DateTime? tasksGeneratedOn,
    bool clearTasksGeneratedOn = false,
  }) =>
      GardenJournalModel(
        parcelId: parcelId,
        cropName: cropName ?? this.cropName,
        tasks: tasks ?? this.tasks,
        recommendations: recommendations ?? this.recommendations,
        notes: notes ?? this.notes,
        photoLabels: photoLabels ?? this.photoLabels,
        photoData: photoData ?? this.photoData,
        tasksGeneratedOn: clearTasksGeneratedOn
            ? null
            : tasksGeneratedOn ?? this.tasksGeneratedOn,
      );

  Map<String, dynamic> toJson() => {
        'parcelId': parcelId,
        'cropName': cropName,
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'recommendations': recommendations,
        'notes': notes.map((note) => note.toJson()).toList(),
        'photoLabels': photoLabels,
        'photoData': photoData,
        'tasksGeneratedOn': tasksGeneratedOn?.toIso8601String(),
      };

  factory GardenJournalModel.fromJson(Map<String, dynamic> json) {
    final storedNotes = json['notes'];
    final notes = switch (storedNotes) {
      final List<dynamic> list => list
          .map((note) => GardenNoteModel.fromJson(note as Map<String, dynamic>))
          .toList(),
      final String legacyNote when legacyNote.trim().isNotEmpty => [
          GardenNoteModel(
            id: 'legacy-${json['parcelId'] as String}',
            text: legacyNote,
            createdAt: DateTime.fromMillisecondsSinceEpoch(0),
          ),
        ],
      _ => <GardenNoteModel>[],
    };

    return GardenJournalModel(
      parcelId: json['parcelId'] as String,
      cropName: json['cropName'] as String,
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((task) => CropTaskModel.fromJson(task as Map<String, dynamic>))
          .toList(),
      recommendations:
          (json['recommendations'] as List<dynamic>? ?? []).cast<String>(),
      notes: notes,
      photoLabels: (json['photoLabels'] as List<dynamic>? ?? []).cast<String>(),
      photoData: (json['photoData'] as List<dynamic>? ?? []).cast<String>(),
      tasksGeneratedOn: json['tasksGeneratedOn'] == null
          ? null
          : DateTime.parse(json['tasksGeneratedOn'] as String),
    );
  }
}
