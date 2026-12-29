# Product

The principles behind what this product does. Record decisions and their reasons, not a feature list; the code already shows the features.

## Purpose

Shared to-do lists for the people using our mobile app and web client. This API stores the lists, tasks and reminders behind both.

## Principles

- The mobile app and web client are the only callers, so the API serves what they need and is not a public API.
- Completing a task twice succeeds and keeps the first completion time, so a repeated request does no harm (`src/tasks/complete-task.ts`).
- Assumption: every signed-in user shares all lists. The API has no users, owners or membership.
- Assumption: changes stay compatible with client versions already installed, because a mobile app can't be updated all at once.

## Not doing

- Signing users in: our gateway does that.
- Assumption: delivering reminders is not done here yet. The API stores them, and nothing in this repository reads or sends them.

## Vocabulary

- **List**: a named collection of tasks. Names are unique after trimming, and case counts: "Groceries" and "groceries" are two lists. Assumption: the case rule is not a deliberate choice.
- **Task**: an item in one list, open until `completedAt` is set.
- **Reminder**: a future time attached to a task, in Unix seconds.
