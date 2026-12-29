import type { Db } from "../db.ts";

export type Reminder = { id: string; taskId: string; remindAt: number };

export function reminderRepository(db: Db) {
  return {
    insert(reminder: Reminder): void {
      db.prepare("INSERT INTO reminders (id, task_id, remind_at) VALUES (?, ?, ?)").run(
        reminder.id,
        reminder.taskId,
        reminder.remindAt,
      );
    },
  };
}

export type ReminderRepository = ReturnType<typeof reminderRepository>;
