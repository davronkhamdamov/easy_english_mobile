# Word Bank & Spaced Repetition (SRS) Flashcard Module

## Overview
This feature implements the vocabulary inventory and SuperMemo SM-2 Spaced Repetition System (SRS) flashcard review module for the Easy IELTS application.

## Architecture
This module follows Clean Architecture principles (`data`, `domain`, `presentation`, `routes`, `di`).

- `data/`: Remote datasource (`WordBankRemoteDataSourceImpl`), indexed SQLite cache (`WordBankLocalDataSource`), JSON serializable models (`FlashcardItemModel`), repository implementations (`WordBankRepositoryImpl`). Refresh fetches all API pages, including empty results. The SQLite cache is scoped by API host and account and is used only as an offline fallback; bundled vocabulary is never treated as saved words. Review sessions use actual due dates and wait for a successful, idempotent server save before advancing. Failed saves remain on the card with a retry action.
- `domain/`: Entities (`FlashcardItem`), Repository interfaces (`WordBankRepository`), SM-2 algorithm services (`SM2Algorithm`, `ReviewRating`, `SpacedRepetitionSession`), Use cases (`GetWordBankItemsUseCase`, `GetDueFlashcardsUseCase`, `SubmitFlashcardReviewUseCase`, `AddWordUseCase`, `DeleteWordUseCase`).
- `presentation/`: State model (`WordBankState`), Controller/Notifier (`WordBankProvider`), Widgets (`WordBankHeaderStats`, `WordBankFilterBar`, `WordBankItemCard`, `Flashcard3DCard`, etc.), Screens (`WordBankScreen`, `FlashcardReviewScreen`).
- `di/`: Dependency injection declarations (`WordBankDI`).
- `routes/`: GoRouter/Material route declarations (`WordBankRoutes`).

## File Size Rule
All files strictly maintain a line count under 200 lines.
