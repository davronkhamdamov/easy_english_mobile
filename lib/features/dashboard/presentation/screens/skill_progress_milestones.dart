import '../../domain/entities/skill_progress.dart';

typedef SkillMilestone = ({String goal, String exercise});

String milestoneLabel(ProgressSkill skill, int layer) {
  if (skill == ProgressSkill.grammar) return SkillProgress.grammarLevels[layer];
  if (skill == ProgressSkill.vocabulary) return _vocabularyLabels[layer];
  if (layer == 0) return 'Foundation';
  return layer == 5
      ? 'Band 8+'
      : 'Band ${SkillProgress.bandThresholds[layer - 1]}';
}

const _vocabularyLabels = [
  'First meaning',
  'First use',
  'More contexts',
  'More words',
  'Meaning and nuance',
  'Flexible use',
];

const skillMilestones = <ProgressSkill, List<SkillMilestone>>{
  ProgressSkill.listening: [
    (
      goal: 'Understand individual words and some familiar phrases.',
      exercise: 'Listen to a short clip and choose the phrase you heard.',
    ),
    (
      goal:
          'Catch the topic and a few details in a short, familiar conversation.',
      exercise:
          'Listen to a booking conversation and identify the place or time.',
    ),
    (
      goal: 'Follow the main point and some details in everyday speech.',
      exercise: 'Listen to an announcement and complete its notes.',
    ),
    (
      goal: 'Follow a familiar discussion and pick out relevant facts.',
      exercise:
          'Listen to a discussion and complete the missing information in a table.',
    ),
    (
      goal: 'Follow a longer discussion and distinguish the speakers’ views.',
      exercise: 'Match each student in a group discussion to their opinion.',
    ),
    (
      goal:
          'Follow complex academic speech and recognise attitudes or purpose.',
      exercise:
          'Follow a lecture and identify why the speaker presents particular examples.',
    ),
  ],
  ProgressSkill.reading: [
    (
      goal: 'Recognise familiar words, signs, and short phrases.',
      exercise: 'Read a short notice and identify a familiar word or detail.',
    ),
    (
      goal: 'Find explicit facts in short, familiar texts.',
      exercise: 'Scan a paragraph to find a name, date, or number.',
    ),
    (
      goal:
          'Identify the gist and find key details in straightforward passages.',
      exercise:
          'Choose the best heading for a paragraph and locate a supporting detail.',
    ),
    (
      goal:
          'Distinguish main ideas from supporting details in moderately complex texts.',
      exercise: 'Match paragraphs to headings and complete a summary.',
    ),
    (
      goal: 'Follow detailed arguments and recognise the writer’s viewpoint.',
      exercise:
          'Use Yes, No, or Not Given to identify the claims the writer makes.',
    ),
    (
      goal: 'Interpret complex arguments and implied meanings.',
      exercise:
          'Compare viewpoints across an academic passage and infer the writer’s purpose.',
    ),
  ],
  ProgressSkill.writing: [
    (
      goal: 'Write simple sentences about familiar topics.',
      exercise: 'Write a few sentences describing a place you know.',
    ),
    (
      goal: 'Attempt the task with basic ideas and sentence forms.',
      exercise:
          'Read an essay prompt and write two sentences that answer it directly.',
    ),
    (
      goal: 'Address the main parts of the task and link some ideas.',
      exercise: 'Write a paragraph with a main idea and a supporting example.',
    ),
    (
      goal: 'Cover the task requirements and organise ideas clearly.',
      exercise:
          'Summarise the main trends in a chart and support them with figures.',
    ),
    (
      goal: 'Develop a clear position or overview with relevant support.',
      exercise:
          'Write a Task 2 essay with a consistent position and developed examples.',
    ),
    (
      goal:
          'Address the task thoroughly with precise language and well-developed ideas.',
      exercise:
          'Write a timed Task 2 response and revise imprecise wording or unsupported claims.',
    ),
  ],
  ProgressSkill.speaking: [
    (
      goal: 'Use familiar phrases and give short personal answers.',
      exercise: 'Record yourself answering a question about your hometown.',
    ),
    (
      goal:
          'Answer familiar questions with simple sentences and frequent pauses.',
      exercise: 'Answer a few Part 1 questions about your daily routine.',
    ),
    (
      goal:
          'Keep talking on familiar topics with some hesitation and repetition.',
      exercise: 'Use a Part 2 cue card to describe a person you know.',
    ),
    (
      goal:
          'Speak at length and remain understandable despite some hesitation.',
      exercise:
          'Record a full Part 2 turn and listen back for clarity and pacing.',
    ),
    (
      goal: 'Develop answers coherently and paraphrase when needed.',
      exercise:
          'Answer a Part 3 question, explain your view, and support it with an example.',
    ),
    (
      goal:
          'Speak fluently and precisely with consistently clear pronunciation.',
      exercise:
          'Compare different viewpoints in a Part 3 discussion using precise language and clear emphasis.',
    ),
  ],
  ProgressSkill.grammar: [
    (
      goal: 'Build simple sentences with basic word order.',
      exercise:
          'Practise subject pronouns, basic questions, and present-tense forms.',
    ),
    (
      goal: 'Connect simple ideas and describe familiar events.',
      exercise: 'Practise past forms, comparatives, and common connectors.',
    ),
    (
      goal: 'Use a wider range of tenses and clauses.',
      exercise:
          'Practise perfect forms, relative clauses, and common conditionals.',
    ),
    (
      goal: 'Control more complex structures in connected text.',
      exercise:
          'Practise passive forms, reported speech, and complex conditionals.',
    ),
    (
      goal: 'Choose accurate structures to express nuance.',
      exercise: 'Practise hedging, emphasis, and flexible clause structures.',
    ),
    (
      goal: 'Use complex structures flexibly and precisely.',
      exercise:
          'Revise a paragraph to improve precision and vary its sentence structures.',
    ),
  ],
  ProgressSkill.vocabulary: [
    (
      goal:
          'Learn 10 distinct words and use sentence clues to understand them.',
      exercise:
          'Learn a new word, then choose its meaning in “She runs a small café.”',
    ),
    (
      goal: 'Learn 25 distinct words and use some of them accurately yourself.',
      exercise: 'Write a sentence using “run” to mean “manage.”',
    ),
    (
      goal:
          'Learn 50 distinct words and recognise when context changes meaning.',
      exercise: 'Compare “run a café,” “run a mile,” and “run a test.”',
    ),
    (
      goal:
          'Learn 100 distinct words and choose them to fit different situations.',
      exercise:
          'Use “make a decision” and “reach an agreement” in your own examples.',
    ),
    (
      goal:
          'Learn 200 distinct words and distinguish close meanings from context.',
      exercise: 'Decide why a writer chose “cautious” over “reluctant.”',
    ),
    (
      goal:
          'Learn 500 distinct words and use precise vocabulary across topics.',
      exercise:
          'Describe a change at work and a change in your neighbourhood using precise verbs.',
    ),
  ],
};
