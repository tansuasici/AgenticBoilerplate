import { randomUUID } from "node:crypto";
import { fail, ok, type Result } from "../result.ts";
import type { TaskRepository } from "../tasks/repository.ts";
import type { Reminder, ReminderRepository } from "./repository.ts";

export function createReminder(
  reminders: ReminderRepository,
  tasks: TaskRepository,
  taskId: string,
  remindAt: unknown,
): Result<Reminder> {
  if (typeof remindAt !== "number" || !Number.isInteger(remindAt)) {
    return fail("invalid_input", "remindAt must be a Unix time in seconds");
  }
  if (remindAt <= Date.now() / 1000) return fail("invalid_input", "remindAt is in the past");
  if (!tasks.find(taskId)) return fail("not_found", "no such task");
  const reminder = { id: randomUUID(), taskId, remindAt };
  reminders.insert(reminder);
  return ok(reminder);
}
