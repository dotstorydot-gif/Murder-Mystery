import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/case_file.dart';

// ─── Game State ─────────────────────────────────────────────────────────────

enum GamePhase { intro, investigation, interrogation, accusation, complete, gameOver }

class GameState {
  final CaseFile? caseFile;
  final GamePhase phase;
  final Set<String> foundClueIds;
  final Set<String> collectedEvidenceIds; // in evidence bag
  final Map<String, String> suspectMoods; // suspectId -> mood
  final Map<String, List<String>> presentedEvidence; // suspectId -> [clueIds]
  final Set<String> confessedSuspectIds;
  final bool isLoading;
  final String? error;
  final String? currentMessage; // notification popup text
  final int energyPoints;
  final int hintsRemaining;
  final List<String> notes;
  final Set<String> unlockedLocations;
  final List<Map<String, String>> interrogationHistory; // [{suspectId, clueId, response}]


  const GameState({
    this.caseFile,
    this.phase = GamePhase.intro,
    this.foundClueIds = const {},
    this.collectedEvidenceIds = const {},
    this.suspectMoods = const {},
    this.presentedEvidence = const {},
    this.confessedSuspectIds = const {},
    this.isLoading = false,
    this.error,
    this.currentMessage,
    this.energyPoints = 10,
    this.hintsRemaining = 3,
    this.notes = const [],
    this.unlockedLocations = const {'Crime Scene'},
    this.interrogationHistory = const [],
  });


  GameState copyWith({
    CaseFile? caseFile,
    GamePhase? phase,
    Set<String>? foundClueIds,
    Set<String>? collectedEvidenceIds,
    Map<String, String>? suspectMoods,
    Map<String, List<String>>? presentedEvidence,
    Set<String>? confessedSuspectIds,
    bool? isLoading,
    String? error,
    String? currentMessage,
    int? energyPoints,
    int? hintsRemaining,
    List<String>? notes,
    Set<String>? unlockedLocations,
    List<Map<String, String>>? interrogationHistory,
    bool clearMessage = false,

  }) {
    return GameState(
      caseFile: caseFile ?? this.caseFile,
      phase: phase ?? this.phase,
      foundClueIds: foundClueIds ?? this.foundClueIds,
      collectedEvidenceIds: collectedEvidenceIds ?? this.collectedEvidenceIds,
      suspectMoods: suspectMoods ?? this.suspectMoods,
      presentedEvidence: presentedEvidence ?? this.presentedEvidence,
      confessedSuspectIds: confessedSuspectIds ?? this.confessedSuspectIds,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      currentMessage: clearMessage ? null : (currentMessage ?? this.currentMessage),
      energyPoints: energyPoints ?? this.energyPoints,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      notes: notes ?? this.notes,
      unlockedLocations: unlockedLocations ?? this.unlockedLocations,
      interrogationHistory: interrogationHistory ?? this.interrogationHistory,
    );

  }

  // ─── Derived Getters ───────────────────────────────────────────────────
  bool isClueFound(String clueId) => foundClueIds.contains(clueId);
  bool isClueCollected(String clueId) => collectedEvidenceIds.contains(clueId);

  bool isThreadLocked(String threadId) {
    if (caseFile == null) return true;
    final thread = caseFile!.messages.firstWhere((t) => t.id == threadId, orElse: () => throw Exception('Thread not found'));
    if (!thread.locked) return false;
    if (thread.lockRequires != null) {
      return !isClueFound(thread.lockRequires!);
    }
    return thread.locked;
  }

  String getSuspectMood(String suspectId) => suspectMoods[suspectId] ?? 'neutral';

  List<Clue> get collectedClues {
    if (caseFile == null) return [];
    return caseFile!.clues.where((c) => collectedEvidenceIds.contains(c.id)).toList();
  }

  List<Clue> get allFoundClues {
    if (caseFile == null) return [];
    return caseFile!.clues.where((c) => foundClueIds.contains(c.id)).toList();
  }
}

// ─── Game Notifier ──────────────────────────────────────────────────────────
class GameNotifier extends StateNotifier<GameState> {
  GameNotifier() : super(const GameState());

  /// Load case file from local assets (fallback) or API
  Future<void> loadCase() async {
    state = state.copyWith(isLoading: true);
    try {
      final jsonStr = await rootBundle.loadString('assets/data/case_1.json');
      final caseFile = CaseFile.fromJsonString(jsonStr);
      // Initialize suspect moods
      final moods = {for (final s in caseFile.suspects) s.id: 'neutral'};
      state = state.copyWith(
        caseFile: caseFile,
        isLoading: false,
        phase: GamePhase.intro,
        suspectMoods: moods,
        notes: caseFile.notes,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void startInvestigation() {
    state = state.copyWith(phase: GamePhase.investigation);
  }

  /// Called when player discovers a clue (photo hotspot, etc.)
  void discoverClue(String clueId) {
    if (state.isClueFound(clueId)) return;
    final newFound = {...state.foundClueIds, clueId};
    String? message;

    final clue = state.caseFile?.clues.firstWhere((c) => c.id == clueId);
    if (clue != null) {
      message = '🔍 CLUE FOUND: ${clue.name}';
      // Unlock any dependent content
      _processUnlocks(clue, newFound);
    }

    state = state.copyWith(
      foundClueIds: newFound,
      currentMessage: message,
    );
  }

  void _processUnlocks(Clue clue, Set<String> foundIds) {
    // Unlocks are handled reactively in the UI based on foundClueIds
  }

  /// Add clue to evidence bag
  void collectClue(String clueId) {
    if (!state.isClueFound(clueId)) discoverClue(clueId);
    final newCollected = {...state.collectedEvidenceIds, clueId};
    state = state.copyWith(collectedEvidenceIds: newCollected);
  }

  /// Unlock a file clue (after rewarded ad or IAP)
  void unlockFile(String fileId) {
    if (state.caseFile == null) return;
    final file = state.caseFile!.files.firstWhere((f) => f.id == fileId);
    if (file.clueId != null) {
      discoverClue(file.clueId!);
      collectClue(file.clueId!);
    }
    state = state.copyWith(currentMessage: '🔓 File Decrypted!');
  }

  /// Present evidence to a suspect during interrogation
  String presentEvidence(String suspectId, String clueId) {
    if (state.caseFile == null) return '';
    final suspect = state.caseFile!.suspects.firstWhere((s) => s.id == suspectId);
    final response = suspect.evidenceResponses[clueId] ?? "...";

    // Track presented evidence
    final existing = Map<String, List<String>>.from(state.presentedEvidence);
    existing[suspectId] = [...(existing[suspectId] ?? []), clueId];

    // Update mood based on evidence presented
    String newMood = _calculateMood(suspect, existing[suspectId]!);

    final newMoods = Map<String, String>.from(state.suspectMoods);
    newMoods[suspectId] = newMood;

    // Check for confession trigger
    bool confessed = false;
    if (suspect.confessionTrigger.isNotEmpty) {
      final presentedSet = existing[suspectId]!.toSet();
      confessed = suspect.confessionTrigger.every((c) => presentedSet.contains(c));
    }

    Set<String> newConfessed = Set.from(state.confessedSuspectIds);
    if (confessed && !newConfessed.contains(suspectId)) {
      newConfessed.add(suspectId);
      newMoods[suspectId] = 'defeated';
    }

    // Log to history
    final newHistory = [
      ...state.interrogationHistory,
      {'suspectId': suspectId, 'clueId': clueId, 'response': response}
    ];

    state = state.copyWith(
      presentedEvidence: existing,
      suspectMoods: newMoods,
      confessedSuspectIds: newConfessed,
      interrogationHistory: newHistory,
    );


    if (confessed && suspect.confessionTrigger.isNotEmpty) {
      return '💥 CONFESSION: ${suspect.dialogues['defeated'] ?? response}';
    }
    return response;
  }

  String _calculateMood(Suspect suspect, List<String> presentedClues) {
    final count = presentedClues.length;
    if (count >= 4) return 'defeated';
    if (count >= 3) return 'angry';
    if (count >= 1) return 'nervous';
    return 'neutral';
  }

  /// Player makes an accusation
  void makeAccusation(String suspectId) {
    if (state.caseFile == null) return;
    final isCorrect = suspectId == state.caseFile!.killerId;
    state = state.copyWith(
      phase: isCorrect ? GamePhase.complete : GamePhase.gameOver,
    );
  }

  void clearMessage() => state = state.copyWith(clearMessage: true);

  void restartGame() {
    state = const GameState();
    loadCase();
  }

  void useHint() {
    if (state.hintsRemaining > 0) {
      state = state.copyWith(hintsRemaining: state.hintsRemaining - 1);
    }
  }
  void addHints(int amount) {
    state = state.copyWith(hintsRemaining: state.hintsRemaining + amount);
  }

  void addEnergy(int amount) {
    state = state.copyWith(energyPoints: state.energyPoints + amount);
  }

  void saveNote(String note) {
    state = state.copyWith(notes: [...state.notes, note]);
  }

  void unlockLocation(String locationId) {
    state = state.copyWith(unlockedLocations: {...state.unlockedLocations, locationId});
  }
}

// ─── Providers ──────────────────────────────────────────────────────────────
final gameProvider = StateNotifierProvider<GameNotifier, GameState>((_) => GameNotifier());
