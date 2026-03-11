import 'dart:convert';

// ─── Clue Model ────────────────────────────────────────────────────────────
class Clue {
  final String id;
  final String name;
  final String type;
  final String description;
  bool found;
  final String location;
  final bool locked;
  final String? lockType;
  final String? lockRequires;
  final List<String> unlocks;
  final Map<String, dynamic>? hotspot;
  final String? image;

  Clue({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.found,
    required this.location,
    required this.locked,
    this.lockType,
    this.lockRequires,
    this.unlocks = const [],
    this.hotspot,
    this.image,
  });

  factory Clue.fromJson(Map<String, dynamic> json) => Clue(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        description: json['description'],
        found: json['found'] ?? false,
        location: json['location'],
        locked: json['locked'] ?? false,
        lockType: json['lock_type'],
        lockRequires: json['lock_requires'],
        unlocks: (json['unlocks'] as List<dynamic>?)?.cast<String>() ?? [],
        hotspot: json['hotspot'],
        image: json['image'],
      );

  Clue copyWith({bool? found, bool? locked}) => Clue(
        id: id,
        name: name,
        type: type,
        description: description,
        found: found ?? this.found,
        location: location,
        locked: locked ?? this.locked,
        lockType: lockType,
        lockRequires: lockRequires,
        unlocks: unlocks,
        hotspot: hotspot,
        image: image,
      );
}

// ─── Message Model ─────────────────────────────────────────────────────────
class ChatMessage {
  final String sender;
  final String text;
  final String time;

  ChatMessage({required this.sender, required this.text, required this.time});

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        sender: json['sender'],
        text: json['text'],
        time: json['time'],
      );
}

class MessageThread {
  final String id;
  final String contactId;
  final String contactName;
  final String preview;
  bool locked;
  final String? lockRequires;
  final List<ChatMessage> messages;

  MessageThread({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.preview,
    required this.locked,
    this.lockRequires,
    required this.messages,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) => MessageThread(
        id: json['id'],
        contactId: json['contact_id'],
        contactName: json['contact_name'],
        preview: json['preview'],
        locked: json['locked'] ?? false,
        lockRequires: json['lock_requires'],
        messages: (json['messages'] as List<dynamic>)
            .map((m) => ChatMessage.fromJson(m))
            .toList(),
      );
}

// ─── Photo Model ────────────────────────────────────────────────────────────
class GamePhoto {
  final String id;
  final String image;
  final String caption;
  final bool hasHotspot;
  final String? hotspotClueId;
  final Map<String, dynamic>? hotspot;

  GamePhoto({
    required this.id,
    required this.image,
    required this.caption,
    required this.hasHotspot,
    this.hotspotClueId,
    this.hotspot,
  });

  factory GamePhoto.fromJson(Map<String, dynamic> json) => GamePhoto(
        id: json['id'],
        image: json['image'],
        caption: json['caption'],
        hasHotspot: json['has_hotspot'] ?? false,
        hotspotClueId: json['hotspot_clue_id'],
        hotspot: json['hotspot'],
      );
}

// ─── File Model ─────────────────────────────────────────────────────────────
class GameFile {
  final String id;
  final String name;
  final String type;
  final String icon;
  final String description;
  bool locked;
  final String? lockType;
  final String? clueId;
  final List<Map<String, String>>? content;
  final String? contentDescription;

  GameFile({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.description,
    required this.locked,
    this.lockType,
    this.clueId,
    this.content,
    this.contentDescription,
  });

  factory GameFile.fromJson(Map<String, dynamic> json) => GameFile(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        icon: json['icon'],
        description: json['description'],
        locked: json['locked'] ?? false,
        lockType: json['lock_type'],
        clueId: json['clue_id'],
        content: (json['content'] as List<dynamic>?)
            ?.map((e) => Map<String, String>.from(e as Map))
            .toList(),
        contentDescription: json['content_description'],
      );
}

// ─── Suspect Model ──────────────────────────────────────────────────────────
class Suspect {
  final String id;
  final String name;
  final String relation;
  final int age;
  final String bio;
  final String avatar;
  final List<String> moods;
  final Map<String, String> dialogues;
  final Map<String, String> evidenceResponses;
  final List<String> confessionTrigger;
  final bool isKiller;

  Suspect({
    required this.id,
    required this.name,
    required this.relation,
    required this.age,
    required this.bio,
    required this.avatar,
    required this.moods,
    required this.dialogues,
    required this.evidenceResponses,
    this.confessionTrigger = const [],
    this.isKiller = false,
  });

  String get role => relation;


  factory Suspect.fromJson(Map<String, dynamic> json) => Suspect(
        id: json['id'],
        name: json['name'],
        relation: json['relation'],
        age: json['age'],
        bio: json['bio'],
        avatar: json['avatar'],
        moods: (json['moods'] as List<dynamic>).cast<String>(),
        dialogues: Map<String, String>.from(json['dialogues'] as Map),
        evidenceResponses:
            Map<String, String>.from(json['evidence_responses'] as Map),
        confessionTrigger:
            (json['confession_trigger'] as List<dynamic>?)?.cast<String>() ??
                [],
        isKiller: json['is_killer'] ?? false,
      );
}

// ─── Victim Model ───────────────────────────────────────────────────────────
class Victim {
  final String id;
  final String name;
  final int age;
  final String occupation;
  final String description;

  Victim({
    required this.id,
    required this.name,
    required this.age,
    required this.occupation,
    required this.description,
  });

  String get role => occupation;


  factory Victim.fromJson(Map<String, dynamic> json) => Victim(
        id: json['id'],
        name: json['name'],
        age: json['age'],
        occupation: json['occupation'],
        description: json['description'],
      );
}

// ─── Case File ──────────────────────────────────────────────────────────────
class CaseFile {
  final String caseId;
  final String title;
  final int episode;
  final Victim victim;
  final List<Suspect> suspects;
  final List<Clue> clues;
  final List<MessageThread> messages;
  final List<GamePhoto> photos;
  final String? finalTwist;
  final List<String> notes;

  CaseFile({
    required this.caseId,
    required this.title,
    required this.episode,
    required this.victim,
    required this.suspects,
    required this.clues,
    required this.messages,
    required this.photos,
    required this.files,
    required this.killerId,
    required this.introText,
    this.finalTwist,
    this.notes = const [],
  });

  factory CaseFile.fromJson(Map<String, dynamic> json) => CaseFile(
        caseId: json['case_id'],
        title: json['title'],
        episode: json['episode'],
        victim: Victim.fromJson(json['victim']),
        suspects: (json['suspects'] as List<dynamic>)
            .map((s) => Suspect.fromJson(s))
            .toList(),
        clues: (json['clues'] as List<dynamic>)
            .map((c) => Clue.fromJson(c))
            .toList(),
        messages: (json['messages'] as List<dynamic>)
            .map((m) => MessageThread.fromJson(m))
            .toList(),
        photos: (json['photos'] as List<dynamic>)
            .map((p) => GamePhoto.fromJson(p))
            .toList(),
        files: (json['files'] as List<dynamic>)
            .map((f) => GameFile.fromJson(f))
            .toList(),
        killerId: json['killer_id'],
        introText: json['intro_text'],
        finalTwist: json['final_twist'],
        notes: (json['notes'] as List<dynamic>?)?.cast<String>() ?? [],
      );

  factory CaseFile.fromJsonString(String jsonString) =>
      CaseFile.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
}
