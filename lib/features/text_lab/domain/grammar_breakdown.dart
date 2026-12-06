enum ClauseType {
  main('Main clause'),
  concession('Concession clause'),
  condition('Conditional clause'),
  reason('Reason clause'),
  time('Time clause'),
  relative('Relative clause'),
  content('Content clause'),
  embeddedQuestion('Embedded question'),
  infinitive('Infinitive clause');

  const ClauseType(this.label);

  final String label;
}

enum GrammarRole {
  subject('Subject', 'Who or what the clause is about.'),
  verb('Verb', 'Expresses the action or state.'),
  marker('Clause marker', 'Introduces this clause.'),
  object('Object', 'Who or what the action is directed at.'),
  complement('Complement', 'Completes the meaning of the verb.'),
  adverbial('Adverbial', 'Adds information such as when or why.');

  const GrammarRole(this.label, this.explanation);

  final String label;
  final String explanation;
}

typedef GrammarPart = ({GrammarRole role, String text, bool isExplicit});

class GrammarClause {
  const GrammarClause({
    required this.type,
    required this.text,
    required this.subject,
    required this.verb,
    required this.explanation,
    this.attachment,
    this.marker,
    this.object,
    this.complement,
    this.adverbial,
    this.hasExplicitSubject = true,
    this.children = const [],
  });

  final ClauseType type;
  final String text;
  final String subject;
  final String verb;
  final String explanation;
  final String? attachment;
  final String? marker;
  final String? object;
  final String? complement;
  final String? adverbial;
  final bool hasExplicitSubject;
  final List<GrammarClause> children;

  List<GrammarPart> get parts => [
    if (marker case final marker?)
      (role: GrammarRole.marker, text: marker, isExplicit: true),
    (role: GrammarRole.subject, text: subject, isExplicit: hasExplicitSubject),
    (role: GrammarRole.verb, text: verb, isExplicit: true),
    if (object case final object?)
      (role: GrammarRole.object, text: object, isExplicit: true),
    if (complement case final complement?)
      (role: GrammarRole.complement, text: complement, isExplicit: true),
    if (adverbial case final adverbial?)
      (role: GrammarRole.adverbial, text: adverbial, isExplicit: true),
  ];

  Iterable<GrammarClause> get subtree sync* {
    yield this;
    for (final child in children) {
      yield* child.subtree;
    }
  }
}

class GrammarBreakdownExample {
  const GrammarBreakdownExample({
    required this.label,
    required this.sentenceType,
    required this.sentence,
    required this.clauses,
  });

  final String label;
  final String sentenceType;
  final String sentence;
  final List<GrammarClause> clauses;

  Iterable<GrammarClause> get allClauses =>
      clauses.expand((clause) => clause.subtree);

  GrammarClause? parentOf(GrammarClause clause) => allClauses
      .where((candidate) => candidate.children.contains(clause))
      .firstOrNull;

  Iterable<GrammarClause> ancestorsOf(GrammarClause clause) sync* {
    final parent = parentOf(clause);
    if (parent != null) {
      yield* ancestorsOf(parent);
      yield parent;
    }
  }
}
