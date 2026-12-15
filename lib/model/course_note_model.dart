class CourseNotesModel {
  CourseNotesModel({
    required this.success,
    required this.notes,
  });

  final bool success;
  final List<CourseNote> notes;

  factory CourseNotesModel.fromJson(Map<String, dynamic> json) {
    final rawSuccess = json["sucess"] ?? json["success"];
    final parsedSuccess = rawSuccess is bool
        ? rawSuccess
        : (rawSuccess == 1 || rawSuccess?.toString().toLowerCase() == 'true');
    final rawNotes = json["Notes"] ?? json["notes"] ?? json["data"];

    return CourseNotesModel(
      success: parsedSuccess,
      notes: rawNotes is List
          ? rawNotes
              .whereType<Map>()
              .map((x) => CourseNote.fromJson(Map<String, dynamic>.from(x)))
              .toList()
          : [],
    );
  }
}

class CourseNote {
  CourseNote({
    required this.noteId,
    required this.notePdf,
    required this.notesUrl,
    required this.noteTitle,
    required this.postedOn,
    required this.noteDescription,
  });

  final int? noteId;
  final String? notePdf;
  final String? notesUrl;
  final String? noteTitle;
  final String? postedOn;
  final String? noteDescription;

  bool get isFile => notePdf != null && notePdf!.trim().isNotEmpty;
  bool get hasLink => notesUrl != null && notesUrl!.trim().isNotEmpty;

  String? get resolvedFileUrl {
    final raw = notePdf?.trim() ?? '';
    if (raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    final cleanPath = raw.replaceFirst(RegExp(r'^/+'), '');
    return 'https://mentor.codeit.com.np/storage/$cleanPath';
  }

  String? get resolvedLinkUrl {
    final raw = notesUrl?.trim() ?? '';
    if (raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return 'https://$raw';
  }

  String get fileExtension {
    final raw = notePdf?.trim() ?? '';
    if (!raw.contains('.')) return 'FILE';
    final ext = raw.split('.').last.split('?').first.trim().toUpperCase();
    return ext.isEmpty || ext.length > 5 ? 'FILE' : ext;
  }

  factory CourseNote.fromJson(Map<String, dynamic> json) {
    return CourseNote(
      noteId: int.tryParse(json["note_id"]?.toString() ?? ''),
      notePdf: json["note_pdf"]?.toString(),
      notesUrl: json["notes_url"]?.toString(),
      noteTitle: json["note_title"]?.toString(),
      postedOn: json["posted_on"]?.toString(),
      noteDescription: json["note_description"]?.toString(),
    );
  }
}
