class WordInfo {
  final String word;
  final String ipa;
  final String persianMeaning;
  final String nuanceNote;
  final String exampleEn;
  final String exampleFa;

  const WordInfo({
    required this.word,
    required this.ipa,
    required this.persianMeaning,
    required this.nuanceNote,
    required this.exampleEn,
    required this.exampleFa,
  });
}

class DialogueLine {
  final String speaker;
  final String en;
  final String fa;
  final String? connectedSpeechTip;

  const DialogueLine({
    required this.speaker,
    required this.en,
    required this.fa,
    this.connectedSpeechTip,
  });
}

class RegisterVariant {
  final String formalEn;
  final String neutralEn;
  final String casualEn;
  final String meaningFa;

  const RegisterVariant({
    required this.formalEn,
    required this.neutralEn,
    required this.casualEn,
    required this.meaningFa,
  });
}

class GateQuestion {
  final String promptFa;
  final String audioEn;
  final List<String> optionsEn;
  final int correctIndex;

  const GateQuestion({
    required this.promptFa,
    required this.audioEn,
    required this.optionsEn,
    required this.correctIndex,
  });
}

class LessonItem {
  final String id;
  final int order;
  final String titleFa;
  final String level;
  final String topicFa;
  final List<DialogueLine> lines;
  final List<String> storySentencesEn;
  final List<String> storySentencesFa;
  final RegisterVariant registerVariant;
  final String puzzlePromptFa;
  final List<String> puzzleWords;
  final String puzzleAnswerEn;
  final List<String> dictationSentences;
  final List<GateQuestion> gateExam;
  final List<SrsSeed> srsSeeds;

  const LessonItem({
    required this.id,
    required this.order,
    required this.titleFa,
    required this.level,
    required this.topicFa,
    required this.lines,
    required this.storySentencesEn,
    required this.storySentencesFa,
    required this.registerVariant,
    required this.puzzlePromptFa,
    required this.puzzleWords,
    required this.puzzleAnswerEn,
    required this.dictationSentences,
    required this.gateExam,
    required this.srsSeeds,
  });
}

class SrsSeed {
  final String id;
  final String frontEn;
  final String backFa;
  final String exampleEn;
  final String clozeEn;
  final String clozeAnswer;
  final String collocationNote;

  const SrsSeed({
    required this.id,
    required this.frontEn,
    required this.backFa,
    required this.exampleEn,
    required this.clozeEn,
    required this.clozeAnswer,
    required this.collocationNote,
  });
}

class RoleplayStep {
  final String botEn;
  final String botFa;
  final String hint1Fa;
  final String hint2Keywords;
  final String hint3FullEn;
  final List<String> acceptedKeywords;

  const RoleplayStep({
    required this.botEn,
    required this.botFa,
    required this.hint1Fa,
    required this.hint2Keywords,
    required this.hint3FullEn,
    required this.acceptedKeywords,
  });
}

class RoleplayScenario {
  final String id;
  final String titleFa;
  final String settingFa;
  final String level;
  final List<RoleplayStep> steps;

  const RoleplayScenario({
    required this.id,
    required this.titleFa,
    required this.settingFa,
    required this.level,
    required this.steps,
  });
}

class SrsCard {
  final String id;
  final String frontEn;
  final String backFa;
  final String exampleEn;
  final String clozeEn;
  final String clozeAnswer;
  final String collocationNote;
  final bool isActiveMastered;
  final bool isBookmarked;
  final double stability;
  final double difficulty;
  final int reps;
  final int lapses;
  final DateTime dueDate;

  const SrsCard({
    required this.id,
    required this.frontEn,
    required this.backFa,
    required this.exampleEn,
    required this.clozeEn,
    required this.clozeAnswer,
    required this.collocationNote,
    required this.isActiveMastered,
    required this.isBookmarked,
    required this.stability,
    required this.difficulty,
    required this.reps,
    required this.lapses,
    required this.dueDate,
  });

  SrsCard copyWith({
    bool? isActiveMastered,
    bool? isBookmarked,
    double? stability,
    double? difficulty,
    int? reps,
    int? lapses,
    DateTime? dueDate,
  }) {
    return SrsCard(
      id: id,
      frontEn: frontEn,
      backFa: backFa,
      exampleEn: exampleEn,
      clozeEn: clozeEn,
      clozeAnswer: clozeAnswer,
      collocationNote: collocationNote,
      isActiveMastered: isActiveMastered ?? this.isActiveMastered,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
