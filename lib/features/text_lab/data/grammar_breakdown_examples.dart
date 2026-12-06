import '../domain/grammar_breakdown.dart';

const grammarBreakdownExamples = [
  GrammarBreakdownExample(
    label: 'The trail',
    sentenceType: 'Complex sentence',
    sentence:
        'We followed the guide who knew where the trail stayed dry, '
        'although the forecast warned that the roads might flood.',
    clauses: [
      GrammarClause(
        type: ClauseType.main,
        text: 'We followed the guide who knew where the trail stayed dry',
        subject: 'We',
        verb: 'followed',
        object: 'the guide who knew where the trail stayed dry',
        explanation: 'The main action is that we followed the guide.',
        children: [
          GrammarClause(
            type: ClauseType.relative,
            text: 'who knew where the trail stayed dry',
            subject: 'who',
            verb: 'knew',
            complement: 'where the trail stayed dry',
            attachment: 'the guide',
            explanation: 'This clause tells us which guide we followed.',
            children: [
              GrammarClause(
                type: ClauseType.embeddedQuestion,
                text: 'where the trail stayed dry',
                marker: 'where',
                subject: 'the trail',
                verb: 'stayed',
                complement: 'dry',
                attachment: 'knew',
                explanation:
                    'This clause answers “What did the guide know?” '
                    'The subject comes before the verb in the embedded question.',
              ),
            ],
          ),
        ],
      ),
      GrammarClause(
        type: ClauseType.concession,
        text: 'although the forecast warned that the roads might flood',
        marker: 'although',
        subject: 'the forecast',
        verb: 'warned',
        complement: 'that the roads might flood',
        attachment: 'We followed the guide',
        explanation:
            '“Although” introduces a warning that might have made us '
            'change our plans.',
        children: [
          GrammarClause(
            type: ClauseType.content,
            text: 'that the roads might flood',
            marker: 'that',
            subject: 'the roads',
            verb: 'might flood',
            attachment: 'warned',
            explanation: 'The “that” clause gives the content of the warning.',
          ),
        ],
      ),
    ],
  ),
  GrammarBreakdownExample(
    label: 'The library',
    sentenceType: 'Complex sentence',
    sentence:
        'If the librarian confirms that the room we booked is free, '
        'we can start the workshop before the doors open.',
    clauses: [
      GrammarClause(
        type: ClauseType.condition,
        text: 'If the librarian confirms that the room we booked is free',
        marker: 'If',
        subject: 'the librarian',
        verb: 'confirms',
        complement: 'that the room we booked is free',
        attachment: 'we can start the workshop',
        explanation: '“If” introduces the condition for starting the workshop.',
        children: [
          GrammarClause(
            type: ClauseType.content,
            text: 'that the room we booked is free',
            marker: 'that',
            subject: 'the room we booked',
            verb: 'is',
            complement: 'free',
            attachment: 'confirms',
            explanation: 'This is what the librarian needs to confirm.',
            children: [
              GrammarClause(
                type: ClauseType.relative,
                text: 'we booked',
                subject: 'we',
                verb: 'booked',
                attachment: 'the room',
                explanation:
                    'This clause identifies the room. The relative '
                    'pronoun is optional here, as in “the room that we booked”.',
              ),
            ],
          ),
        ],
      ),
      GrammarClause(
        type: ClauseType.main,
        text: 'we can start the workshop before the doors open',
        subject: 'we',
        verb: 'can start',
        object: 'the workshop',
        adverbial: 'before the doors open',
        explanation: 'This clause says what we can do if the room is free.',
        children: [
          GrammarClause(
            type: ClauseType.time,
            text: 'before the doors open',
            marker: 'before',
            subject: 'the doors',
            verb: 'open',
            attachment: 'can start the workshop',
            explanation: '“Before” tells us when we can start the workshop.',
          ),
        ],
      ),
    ],
  ),
  GrammarBreakdownExample(
    label: 'The report',
    sentenceType: 'Compound-complex sentence',
    sentence:
        'The editor accepted the report because the figures matched the '
        'records, but she asked us to revise the section that explained how '
        'the data was collected.',
    clauses: [
      GrammarClause(
        type: ClauseType.main,
        text:
            'The editor accepted the report because the figures matched the records',
        subject: 'The editor',
        verb: 'accepted',
        object: 'the report',
        adverbial: 'because the figures matched the records',
        explanation:
            'The editor’s first action was accepting the report. '
            '“But” joins this main clause to the next one.',
        children: [
          GrammarClause(
            type: ClauseType.reason,
            text: 'because the figures matched the records',
            marker: 'because',
            subject: 'the figures',
            verb: 'matched',
            object: 'the records',
            attachment: 'accepted the report',
            explanation:
                '“Because” introduces the reason she accepted the report.',
          ),
        ],
      ),
      GrammarClause(
        type: ClauseType.main,
        text:
            'she asked us to revise the section that explained how the data was collected',
        subject: 'she',
        verb: 'asked',
        object: 'us',
        complement:
            'to revise the section that explained how the data was collected',
        attachment: 'but',
        explanation:
            '“But” links the editor’s request to her earlier decision.',
        children: [
          GrammarClause(
            type: ClauseType.infinitive,
            text:
                'to revise the section that explained how the data was collected',
            subject: 'us',
            hasExplicitSubject: false,
            verb: 'to revise',
            object: 'the section that explained how the data was collected',
            attachment: 'asked us',
            explanation: 'This clause says what she asked us to do.',
            children: [
              GrammarClause(
                type: ClauseType.relative,
                text: 'that explained how the data was collected',
                subject: 'that',
                verb: 'explained',
                complement: 'how the data was collected',
                attachment: 'the section',
                explanation:
                    'This clause identifies the section she wanted revised.',
                children: [
                  GrammarClause(
                    type: ClauseType.embeddedQuestion,
                    text: 'how the data was collected',
                    marker: 'how',
                    subject: 'the data',
                    verb: 'was collected',
                    attachment: 'explained',
                    explanation:
                        'This clause describes what the section explains. '
                        '“Was collected” is in the passive voice.',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
