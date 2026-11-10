import '../../domain/entities/grammar_exercise.dart';
import '../../domain/entities/grammar_mistake_record.dart';
import '../../domain/entities/grammar_rule.dart';
import '../../domain/entities/grammar_topic.dart';

/// Test helper providing mock topics for unit testing.
class GrammarSeedData {
  GrammarSeedData._();

  static List<GrammarTopic> get sampleTopics => [
        GrammarTopic(
          id: 'articles_guide',
          title: 'Articles: A, An, The & Zero Article',
          description: 'Master definite, indefinite, and zero articles for academic writing.',
          category: 'Determiners & Nouns',
          cefrLevel: 'A2',
          isCompleted: true,
          progressPercent: 100.0,
          status: GrammarTopicStatus.completed,
          masteryPercentage: 100.0,
          orderIndex: 1,
          prerequisiteIds: const [],
          iconName: 'article',
          rules: const [
            GrammarRule(
              id: 'rule_a_an',
              title: 'A vs An Sound Rule',
              summary: 'Rule based on phonetic vowel sounds',
              detailedExplanation: 'Use A before consonant sounds, An before vowel sounds.',
              examples: ['a university (/juː/)', 'an honest man (/ɒ/)'],
              commonPitfalls: ['an university', 'a hour'],
              tip: 'Focus on the initial sound, not the spelling letter.',
            ),
          ],
          exercises: const [
            GrammarExercise(
              id: 'ex_1',
              topicId: 'articles_guide',
              prompt: 'She brought ___ apple.',
              type: ExerciseType.fillInTheBlank,
              options: ['a', 'an', 'the'],
              correctAnswer: 'an',
              explanation: 'Apple starts with a vowel sound.',
              difficultyScore: 1,
            ),
          ],
        ),
        GrammarTopic(
          id: 'conditionals_guide',
          title: 'Conditionals & Inversion',
          description: 'Master Band 8+ hypothetical structures and formal inversions for Task 2.',
          category: 'Complex Sentences',
          cefrLevel: 'B2',
          isCompleted: false,
          progressPercent: 40.0,
          status: GrammarTopicStatus.current,
          masteryPercentage: 40.0,
          orderIndex: 2,
          prerequisiteIds: const [],
          iconName: 'flash',
          rules: const [
            GrammarRule(
              id: 'rule_cond_inversion',
              title: 'Third Conditional Inversion',
              summary: 'Inverted formal conditional clauses',
              detailedExplanation: 'Replace "If + Subject + had" with "Had + Subject + past participle".',
              examples: ['Had the government enacted the policy, outcomes would have improved.'],
              commonPitfalls: ['If I would have known...'],
              tip: 'Use inverted conditionals in Task 2 essays for high grammatical range.',
            ),
          ],
          exercises: const [
            GrammarExercise(
              id: 'ex_cond_1',
              topicId: 'conditionals_guide',
              prompt: '___ we recognized the warning signs, we would have mitigated the risks.',
              type: ExerciseType.fillInTheBlank,
              options: ['Had', 'Were', 'If', 'Did'],
              correctAnswer: 'Had',
              explanation: '"Had we recognized" is the correct inverted third conditional form.',
              difficultyScore: 2,
            ),
          ],
        ),
        GrammarTopic(
          id: 'relative_clauses',
          title: 'Relative & Noun Clauses',
          description: 'Avoid run-on sentences and boost cohesion with defining and non-defining clauses.',
          category: 'Syntax & Cohesion',
          cefrLevel: 'B2',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 3,
          prerequisiteIds: const [],
          iconName: 'link',
          rules: const [
            GrammarRule(
              id: 'rule_rel_clauses',
              title: 'Non-Defining Relative Clauses',
              summary: 'Extra information set off by commas',
              detailedExplanation: 'Always use "which" or "who" with commas; never use "that" in non-defining clauses.',
              examples: ['The laboratory, which opened last month, is state-of-the-art.'],
              commonPitfalls: ['The laboratory, that opened last month...'],
              tip: 'Use commas when the clause can be removed without altering the sentence identity.',
            ),
          ],
          exercises: const [
            GrammarExercise(
              id: 'ex_rel_1',
              topicId: 'relative_clauses',
              prompt: 'Dr. Miller, ___ pioneered this methodology, gave the speech.',
              type: ExerciseType.fillInTheBlank,
              options: ['who', 'that', 'which', 'whom'],
              correctAnswer: 'who',
              explanation: 'Non-defining clauses referring to persons require "who".',
              difficultyScore: 2,
            ),
          ],
        ),
        GrammarTopic(
          id: 'passive_voice',
          title: 'Passive Voice Mastery',
          description: 'Academic reporting verbs and objective style for Task 1 reports and essays.',
          category: 'Academic Style',
          cefrLevel: 'B2',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 4,
          prerequisiteIds: const [],
          iconName: 'science',
          rules: const [
            GrammarRule(
              id: 'rule_pass_voice',
              title: 'Impersonal Passive Structures',
              summary: 'Objective reporting style',
              detailedExplanation: 'Use "It is widely believed that..." or "X is expected to..." to report ideas academically.',
              examples: ['It is widely acknowledged that renewable energy reduces emissions.'],
              commonPitfalls: ['People are acknowledged that...'],
              tip: 'Ideal for IELTS Task 1 process descriptions and formal Task 2 thesis statements.',
            ),
          ],
          exercises: const [
            GrammarExercise(
              id: 'ex_pass_1',
              topicId: 'passive_voice',
              prompt: 'The raw beans ___ before being roasted.',
              type: ExerciseType.fillInTheBlank,
              options: ['are fermented', 'fermenting', 'have fermented', 'is fermented'],
              correctAnswer: 'are fermented',
              explanation: 'Plural subject "beans" takes plural passive "are fermented".',
              difficultyScore: 2,
            ),
          ],
        ),
        GrammarTopic(
          id: 'subject_verb_agreement',
          title: 'Subject-Verb Agreement',
          description: 'Advanced diagnostics to eliminate intervening modifier and collective noun errors.',
          category: 'Accuracy & Diagnostics',
          cefrLevel: 'B1',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 5,
          prerequisiteIds: const [],
          iconName: 'spellcheck',
          rules: const [
            GrammarRule(
              id: 'rule_sva_modifiers',
              title: 'Intervening Modifiers Trap',
              summary: 'Agree verb with head noun',
              detailedExplanation: 'The verb agrees with the head subject noun, ignoring prepositional phrases in between.',
              examples: ['The bouquet of freshly picked flowers smells wonderful.'],
              commonPitfalls: ['The bouquet of flowers smell wonderful.'],
              tip: 'Identify the singular/plural property of the head noun first.',
            ),
          ],
          exercises: const [
            GrammarExercise(
              id: 'ex_sva_1',
              topicId: 'subject_verb_agreement',
              prompt: 'The collection of historic documents ___ on display.',
              type: ExerciseType.fillInTheBlank,
              options: ['is', 'are', 'were', 'being'],
              correctAnswer: 'is',
              explanation: '"Collection" is singular, requiring "is".',
              difficultyScore: 1,
            ),
          ],
        ),
      ];

  static List<GrammarMistakeRecord> get sampleMistakes => [
        GrammarMistakeRecord(
          id: 'mistake_301',
          originalText: 'I am working here since 2020.',
          correctedText: 'I have been working here since 2020.',
          ruleCategory: 'Present Perfect Continuous',
          occurrenceCount: 3,
          lastFailedAt: DateTime.now(),
          explanation: 'Use present perfect continuous with since/for.',
        ),
      ];
}
