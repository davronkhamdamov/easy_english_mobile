import '../../../grammar/domain/entities/grammar_exercise.dart';
import '../../../grammar/domain/entities/grammar_rule.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';

/// Curated IELTS & Academic Vocabulary Topics with comprehensive article lessons
/// rendered via [DSRichMarkdown].
class VocabularyTopicSeedData {
  VocabularyTopicSeedData._();

  static List<GrammarTopic> get topics => [
        // =====================================================================
        // TOPIC 1: Top 200 Academic Words & Nuanced Senses
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_academic_200',
          type: 'vocabulary',
          title: 'Top 200 Academic Words',
          description:
              'High-frequency polysemes, academic collocations & Band 8.0 contextual substitutions.',
          category: 'Academic Lexicon',
          cefrLevel: 'C1',
          isCompleted: false,
          progressPercent: 45.0,
          status: GrammarTopicStatus.current,
          masteryPercentage: 45.0,
          orderIndex: 1,
          iconName: 'psychology',
          rules: [
            GrammarRule(
              id: 'rule_vocab_address',
              title: 'Polysemy: "Address" in Academic Contexts',
              summary: 'Confronting and resolving problems rather than physical locations',
              detailedExplanation:
                  'In academic discourse and IELTS Writing Task 2, "address" rarely means a postal destination. It operates as a transitive verb meaning to directly tackle, manage, or investigate a systemic issue.',
              examples: [
                'The municipal council must urgently address runaway urban inequality.',
                'The concluding chapter addresses the methodological limitations of the clinical trial.',
              ],
              commonPitfalls: [
                'Using "discuss about the problem" instead of "address the problem"',
                'Writing "solve" repeatedly when "address" denotes taking steps towards resolution',
              ],
              tip: 'Collocates strongly with: issue, concern, deficiency, imbalance, crisis.',
            ),
            GrammarRule(
              id: 'rule_vocab_compromise',
              title: 'Polysemy: "Compromise" as Vulnerability',
              summary: 'To endanger or undermine integrity, beyond mutual agreement',
              detailedExplanation:
                  'While standard usage refers to settling a dispute by mutual concession, academic papers frequently employ "compromise" to denote weakening or exposing something to risk.',
              examples: [
                'Deforestation severely compromises local ecosystem stability.',
                'Cybersecurity vulnerabilities could compromise critical national infrastructure.',
              ],
              commonPitfalls: [
                'Assuming "compromise" is always positive or cooperative',
              ],
              tip: 'Use when analyzing impacts in Task 2 essays (e.g., "compromising public health").',
            ),
          ],
          markdownContent: '''# 🧠 Top 200 Academic Words: Nuanced Meanings & Collocations

Academic English demands exactness. In the Academic Word List (AWL), the most versatile words are **polysemes**—terms whose meanings shift profoundly depending on whether they appear in everyday speech or scholarly research.

Achieving IELTS Band 7.5+ requires recognizing these subtle semantic shifts and employing them naturally in **Task 2 Essays** and **Task 1 Reports**.

---

## 1. High-Yield Academic Polysemes

| Word | General Everyday Meaning | Academic / Scholarly Meaning | Status |
| :--- | :--- | :--- | :--- |
| **Address** | A postal residence | To tackle, confront, or begin resolving a systemic dilemma | [badge:primary:C1 Lexicon] |
| **Compromise** | A negotiated agreement | To undermine, weaken, or expose to risk | [badge:danger:Risk Context] |
| **Facilitate** | To make something easier | To provide the conditions enabling a complex process | [badge:success:High Impact] |
| **Advocate** | A lawyer or representative | To publicly argue for or support a specific policy | [badge:primary:C1 Lexicon] |
| **Accommodate** | To provide lodging | To adapt to fit differing requirements or perspectives | [badge:neutral:Adaptation] |

> [!IMPORTANT] Semantic Shift: Sound Spoken vs Formal Written
> Notice how the academic definitions focus on **abstract systems**, **processes**, and **causality**, rather than physical actions.

---

## 2. In-Depth Word Breakdown & Band Upgrades

### A. "Address" (/əˈdres/)
- **Spoken Register:** *"Let's talk about the bad traffic in the city."*
- **Band 8.0 Upgrade:** *"Policymakers must enact targeted congestion pricing to ==address severe urban gridlock==."*

> [!TIP] Strong Academic Collocations:
> - `Address the root causes of...`
> - `Address growing concerns regarding...`
> - `Fail to adequately address...`

### B. "Compromise" (/ˈkɒmprəmaɪz/)
- **Standard Meaning:** *"Both parties agreed on a compromise."*
- **Scholarly Meaning:** *"Budgetary constraints must not ==compromise patient safety standards== in regional hospitals."*

| Incorrect Usage | Academic Correction |
| :--- | :--- |
| ❌ *Pollution damages the health.* | ✅ *Prolonged exposure to pollutants **compromises respiratory health**.* |
| ❌ *The mistake made the research bad.* | ✅ *Methodological oversights **compromised the validity** of the findings.* |

---

## 3. Lexical Precision Checklist

- [x] Distinguish literal meanings from metaphorical academic functions.
- [x] Verify preposition partnerships (e.g., *advocate for [noun]* vs *advocate [gerund]*).
- [x] Replace vague verbs like *fix*, *deal with*, and *sort out* with *address*, *rectify*, and *ameliorate*.
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_acad_1',
              topicId: 'vocab_academic_200',
              prompt:
                  'Choose the sentence where "address" is used in its correct formal academic sense:',
              type: ExerciseType.multipleChoice,
              options: [
                'He wrote his address on the envelope before mailing it.',
                'The proposed legislation fails to address the underlying socioeconomic drivers of crime.',
                'She asked for the address of the nearest grocery store.',
                'They will address a letter to the customer next week.',
              ],
              correctAnswer:
                  'The proposed legislation fails to address the underlying socioeconomic drivers of crime.',
              explanation:
                  '> [!IMPORTANT] Academic Usage of "Address"\n> In formal essays, "address" functions as a transitive verb meaning to confront, handle, or resolve a systemic issue.',
              difficultyScore: 2,
            ),
            GrammarExercise(
              id: 'ex_vocab_acad_2',
              topicId: 'vocab_academic_200',
              prompt:
                  'Fill in the blank: "Neglecting seismic building codes severely _____ the structural safety of multi-storey complexes."',
              type: ExerciseType.multipleChoice,
              options: [
                'compromises',
                'negotiates',
                'accommodates',
                'facilitates',
              ],
              correctAnswer: 'compromises',
              explanation:
                  '"Compromise" here means to weaken, imperil, or expose to catastrophic risk.',
              difficultyScore: 3,
            ),
          ],
        ),

        // =====================================================================
        // TOPIC 2: Topic Collocations: Environment & Climate
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_collocations_env',
          type: 'vocabulary',
          title: 'Topic Collocations: Environment',
          description:
              'Essential phrasal verbs, verb-noun collocations & precision terms for Task 2 essays.',
          category: 'Topic Collocations',
          cefrLevel: 'B2',
          isCompleted: true,
          progressPercent: 100.0,
          status: GrammarTopicStatus.completed,
          masteryPercentage: 100.0,
          orderIndex: 2,
          iconName: 'eco',
          rules: [
            GrammarRule(
              id: 'rule_colloc_deplete',
              title: 'Collocation: Depleting Natural Resources',
              summary: 'Use "deplete" with finite physical stocks',
              detailedExplanation:
                  '"Deplete" implies reducing the supply of something until very little or none remains. It pairs with resources, reserves, and ozone layer.',
              examples: [
                'Unregulated deep-sea trawling rapidly depletes marine stocks.',
                'Over-extraction continues to deplete non-renewable groundwater aquifers.',
              ],
              commonPitfalls: ['Saying "decrease natural resources" instead of "deplete natural resources"'],
              tip: 'Pairs with: natural resources, fossil fuel reserves, soil nutrients.',
            ),
          ],
          markdownContent: '''# 🌿 Topic Collocations: Environment & Climate Change

Collocations represent **25% of your IELTS Lexical Resource mark**. Rather than memorizing isolated vocabulary, mastering verb-noun and adjective-noun word partnerships demonstrates natural native fluency.

---

## 1. High-Band Environmental Collocation Matrix

| Domain | Low-Band / Spoken Phrase | High-Band Academic Collocation | Status |
| :--- | :--- | :--- | :--- |
| **Damage** | *Hurt nature deeply* | `Wreak havoc on delicate ecosystems` | [badge:danger:Destruction] |
| **Scarcity** | *Use up all water and coal* | `Deplete finite natural resources` | [badge:warning:Depletion] |
| **Action** | *Stop using fossil fuels* | `Phase out fossil fuel subsidies` | [badge:success:Policy Action] |
| **Threat** | *Cause irreversible bad things* | `Trigger ecological tipping points` | [badge:danger:Destruction] |
| **Mitigation** | *Lower the smoke in the air* | `Curb greenhouse gas emissions` | [badge:primary:Mitigation] |

> [!WARNING] Avoid Trite Clichés!
> Never write: *"Environment is a coin with two sides"* or *"Mother nature is crying"*. Examiners penalize informal figurative tropes. Use empirical, scientific terminology instead.

---

## 2. Structural Examples for IELTS Task 2

> [!NOTE] Band 8.5 Task 2 Model Paragraph
> *"Unless industrialized economies **phase out** dependence on coal-fired generation and **curb** anthropogenic carbon outputs, rising ocean temperatures will **trigger irreversible ecological degradation**. Small island developing states are already bearing the brunt of these meteorological disruptions."*

---

## 3. Collocation Precision Table

| Verb | Natural Noun Partnership | Unnatural / Incorrect Partner |
| :--- | :--- | :--- |
| **Mitigate** | `climate risks`, `adverse effects`, `environmental damage` | ❌ *mitigate green energy* |
| **Combat** | `global warming`, `desertification`, `pollution` | ❌ *combat the weather* |
| **Transition to** | `renewable energy`, `circular economy`, `carbon neutrality` | ❌ *transition nature* |
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_env_1',
              topicId: 'vocab_collocations_env',
              prompt:
                  'Complete the sentence: "Developing countries must receive financial assistance to _____ their dependency on fossil fuel infrastructure."',
              type: ExerciseType.multipleChoice,
              options: [
                'phase out',
                'throw away',
                'drop down',
                'switch off',
              ],
              correctAnswer: 'phase out',
              explanation:
                  '"Phase out" is the standard academic phrasal verb meaning to gradually discontinue or eliminate over time.',
              difficultyScore: 2,
            ),
          ],
        ),

        // =====================================================================
        // TOPIC 3: Writing Task 1 Data Verbs & Trends
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_task1_trends',
          type: 'vocabulary',
          title: 'Writing Task 1 Data Verbs',
          description:
              'Dynamic verbs, precision adverbs & preposition formulas for graph & chart analysis.',
          category: 'Task 1 Lexicon',
          cefrLevel: 'B2',
          isCompleted: false,
          progressPercent: 20.0,
          status: GrammarTopicStatus.current,
          masteryPercentage: 20.0,
          orderIndex: 3,
          iconName: 'show_chart',
          rules: [
            GrammarRule(
              id: 'rule_trend_preps',
              title: 'The Preposition Rules: "By" vs "To" vs "At"',
              summary: 'Precise prepositions determine whether you state the difference or the destination',
              detailedExplanation:
                  'Use "by" for the margin of change, "to" for the final end figure, and "at" for plateaus or initial points.',
              examples: [
                'Sales rose by 15% (the increase margin).',
                'Sales rose to 85% (the ending level).',
                'Sales peaked at 92% in August.',
              ],
              commonPitfalls: ['Writing "increased with 15%" instead of "increased by 15%"'],
              tip: 'A change OF 10% = noun phrase; increased BY 10% = verb phrase.',
            ),
          ],
          markdownContent: '''# 📊 Writing Task 1: Data Verbs, Trends & Prepositions

In IELTS Academic Task 1, repeating *"went up"* and *"went down"* caps your Lexical Resource at Band 5.0. To score Band 7.0+, you must demonstrate a sophisticated palette of trend descriptors and rock-solid prepositional accuracy.

---

## 1. Upward, Downward & Stability Verbs

| Trajectory | Moderate Verbs | Dramatic / Sharp Verbs | Plateau / Fluctuation Verbs |
| :--- | :--- | :--- | :--- |
| **Upward** | `increase`, `climb`, `ascend` | `surge`, `skyrocket`, `escalate` | — |
| **Downward** | `decrease`, `decline`, `drop` | `plummet`, `slump`, `tumble` | — |
| **Stable / Mixed** | `level off`, `stabilize` | — | `fluctuate wildly`, `plateau at` |

> [!WARNING] Avoid Redundant Direction Words
> Verbs like **plummet**, **soar**, and **skyrocket** already carry built-in directional meaning!
> - ❌ *The unemployment rate plummeted down in 2023.*
> - ✅ *The unemployment rate **plummeted** to a record low of 3.2% in 2023.*

---

## 2. The Golden Preposition Formula

```text
// Increase / Decrease Formulas:
[Verb] + BY + [Difference Amount]  -> "Car exports grew by 18,000 units."
[Verb] + TO + [Final Destination]  -> "Car exports grew to 120,000 units."
[Noun] + OF + [Difference Amount]  -> "A notable growth of 18,000 units was recorded."
PEAK / PLATEAU + AT + [Value]      -> "Renewable production peaked at 45 megawatts."
```

---

## 3. Precision Adverb Modifiers

| Magnitude | Adverbs | Example Phrase |
| :--- | :--- | :--- |
| **Significant** | `substantially`, `markedly`, `dramatically` | *expenditure expanded substantially* |
| **Moderate** | `steadily`, `progressively`, `consistently` | *literacy rates grew steadily* |
| **Minor** | `marginally`, `negligibly`, `fractionally` | *dipped marginally below baseline* |
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_t1_1',
              topicId: 'vocab_task1_trends',
              prompt:
                  'Select the correct preposition: "Between 2015 and 2020, solar energy adoption increased _____ 14%, reaching 38% of total generation."',
              type: ExerciseType.multipleChoice,
              options: [
                'by',
                'to',
                'at',
                'with',
              ],
              correctAnswer: 'by',
              explanation:
                  '"By" indicates the margin of growth (14%), whereas "reaching 38%" specifies the end destination.',
              difficultyScore: 2,
            ),
          ],
        ),

        // =====================================================================
        // TOPIC 4: Formal Academic Synonyms & Precision Replacements
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_formal_synonyms',
          type: 'vocabulary',
          title: 'Formal Academic Synonyms',
          description:
              'Swap colloquial, repetitive expressions for nuanced C1/C2 scholarly replacements.',
          category: 'Lexical Substitution',
          cefrLevel: 'C1',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 4,
          iconName: 'find_replace',
          rules: [
            GrammarRule(
              id: 'rule_synonym_register',
              title: 'Matching Register and Tone',
              summary: 'Select words designed for scholarly inquiry rather than casual dialogue',
              detailedExplanation:
                  'Academic essays require formal, impersonal vocabulary. Swapping basic verbs like "get" and "make" with "acquire", "render", or "foster" immediately elevates your band level.',
              examples: [
                'Inadequate diet renders patients susceptible to chronic illness.',
                'Early childhood education fosters cognitive resilience.',
              ],
              commonPitfalls: ['Using archaic or theatrical words like "whilst" or "henceforth" excessively'],
              tip: 'Always ensure your substitute shares the exact transitive grammar as the original.',
            ),
          ],
          markdownContent: '''# 💎 Formal Academic Synonyms: From Band 6 to Band 8+

Many IELTS candidates plateau at Band 6.0 because their essays rely on colloquial spoken vocabulary. Replacing vague, repetitive words with **formal academic equivalents** transforms your writing from conversational to authoritative.

---

## 1. The High-Impact Synonym Transformation Table

| Informal / Spoken Word | Formal Academic Synonym | Band 8.5 Example Sentence |
| :--- | :--- | :--- |
| **Get** | `Acquire`, `Obtain`, `Attain` | *Tertiary graduates **attain** superior career mobility.* |
| **Bad** | `Detrimental`, `Deleterious` | *Excessive screen time exerts a **deleterious** effect on sleep hygiene.* |
| **Good** | `Beneficial`, `Salubrious` | *Urban green spaces provide **salubrious** recreational environments.* |
| **Make** | `Render`, `Foster`, `Engender` | *Automated workflows **render** obsolete manual recordkeeping.* |
| **A lot of** | `A substantial volume of` | *The initiative generated **a substantial volume of** clean energy.* |
| **Think / Believe** | `Posit`, `Contend`, `Assert` | *Sociologists **posit** that urbanization reshapes communal kinship.* |

> [!NOTE] The Faux-Sophistication Trap
> Do not use words purely because they look complicated. A synonym must fit the **grammatical syntax** and **collocational context** of the sentence.

---

## 2. "Make" vs "Render" vs "Foster"

- **Render (+ adjective):** To cause someone or something to become in a particular state.
  - *`The storm rendered the bridge impassable.`*
- **Foster (+ abstract quality):** To encourage the development or growth of ideas or skills.
  - *`Collaborative classrooms foster critical inquiry.`*
- **Engender (+ social condition):** To give rise to a feeling or situation.
  - *`Income disparity engenders social friction.`*
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_syn_1',
              topicId: 'vocab_formal_synonyms',
              prompt:
                  'Which academic verb best replaces "make" in this sentence: "Technological obsolescence can _____ existing factory equipment useless within years."',
              type: ExerciseType.multipleChoice,
              options: [
                'render',
                'foster',
                'engender',
                'acquire',
              ],
              correctAnswer: 'render',
              explanation:
                  '"Render" means to cause someone or something to be in a specified condition, typically followed by an adjective (e.g., "render useless").',
              difficultyScore: 3,
            ),
          ],
        ),

        // =====================================================================
        // TOPIC 5: Speaking Part 2 & 3 Descriptors & Connectors
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_speaking_descriptors',
          type: 'vocabulary',
          title: 'Speaking Fluency Descriptors',
          description:
              'Fluency connectors, stance markers & conversational nuances for Band 7.5–9.0 speech.',
          category: 'Speaking Lexicon',
          cefrLevel: 'B2',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 5,
          iconName: 'record_voice_over',
          rules: [],
          markdownContent: '''# 🎙️ Speaking Fluency Descriptors & Discourse Markers

In IELTS Speaking Part 2 and Part 3, lexical markers allow you to organize your ideas spontaneously, buy thinking time, and modulate your stance with native nuance.

---

## 1. Discourse Marker Toolkit for Part 3

| Communication Function | Natural Speaking Marker | Example in Context |
| :--- | :--- | :--- |
| **Expressing Stance** | `From where I stand...` | *"From where I stand, remote working is here to stay."* |
| **Modulating / Hedging** | `I am inclined to believe that...` | *"I am inclined to believe that consumer habits are shifting."* |
| **Weighing Contrasts** | `Having said that,...` | *"It is costly; having said that, the long-term benefits are immense."* |
| **Clarifying Nuance** | `To put it into perspective...` | *"To put it into perspective, electric cars were virtually nonexistent a decade ago."* |
| **Speculating on Future** | `It is not outside the realm of possibility that...` | *"It is not outside the realm of possibility that AI will automate grading."* |

> [!TIP] Avoid Overused Robotic Fillers
> Replace robotic phrases like *"In my opinion I think that"* with fluid discourse markers like *"From my perspective,"* or *"I would argue that"*.
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_spk_1',
              topicId: 'vocab_speaking_descriptors',
              prompt:
                  'Choose the best connector for introducing a counterpoint while maintaining natural conversational cohesion: "Nuclear power entails massive upfront capital costs; _____, its operational carbon emissions are virtually zero."',
              type: ExerciseType.multipleChoice,
              options: [
                'having said that',
                'first of all',
                'furthermore',
                'as a consequence',
              ],
              correctAnswer: 'having said that',
              explanation:
                  '"Having said that" functions as a natural conversational synonym for "nevertheless" or "on the other hand".',
              difficultyScore: 2,
            ),
          ],
        ),

        // =====================================================================
        // TOPIC 6: High-Impact Phrasal Verbs
        // =====================================================================
        const GrammarTopic(
          id: 'vocab_phrasal_verbs',
          type: 'vocabulary',
          title: 'High-Impact Phrasal Verbs',
          description:
              'Multi-meaning academic phrasal verbs tested in Listening, Reading & Speaking.',
          category: 'Phrasal Verbs',
          cefrLevel: 'C1',
          isCompleted: false,
          progressPercent: 0.0,
          status: GrammarTopicStatus.locked,
          masteryPercentage: 0.0,
          orderIndex: 6,
          iconName: 'auto_stories',
          rules: [],
          markdownContent: '''# ⚡ High-Impact Phrasal Verbs for Academic Success

Phrasal verbs are often labeled as informal, but dozens of **academic phrasal verbs** are vital for natural IELTS Speaking and Academic Reading comprehension.

---

## 1. The Core Academic Phrasal Verbs

| Phrasal Verb | Scholarly Meaning | Example Sentence |
| :--- | :--- | :--- |
| **Account for** | To explain the cause of, or represent a proportion | *"Commercial transport accounts for 24% of global carbon emissions."* |
| **Stem from** | To originate or develop as a result of | *"Many respiratory disorders stem from chronic air pollution."* |
| **Bring about** | To cause something substantial to happen | *"The industrial revolution brought about seismic demographic shifts."* |
| **Carry out** | To execute or conduct a study/experiment | *"Scientists carried out longitudinal clinical evaluations."* |
| **Phase out** | To gradually eliminate a policy or practice | *"The nation pledged to phase out single-use plastics by 2030."* |
''',
          exercises: [
            GrammarExercise(
              id: 'ex_vocab_pv_1',
              topicId: 'vocab_phrasal_verbs',
              prompt:
                  'Fill in the blank: "A great deal of social friction _____ deep-seated economic disparities."',
              type: ExerciseType.multipleChoice,
              options: [
                'stems from',
                'carries out',
                'brings about',
                'phases out',
              ],
              correctAnswer: 'stems from',
              explanation:
                  '"Stem from" means to originate or result from an underlying cause.',
              difficultyScore: 2,
            ),
          ],
        ),
      ];

  /// Find topic by id, or return the first topic as fallback
  static GrammarTopic getTopicById(String id) {
    return topics.firstWhere(
      (t) => t.id == id,
      orElse: () => topics.first,
    );
  }
}
