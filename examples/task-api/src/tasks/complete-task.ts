import { fail, ok, type Result } from "../result.ts";
import type { Task, TaskRepository } from "./repository.ts";

/** Completing a task twice keeps the first completion time. */
export function completeTask(tasks: TaskRepository, id: string, now: Date): Result<Task> {
  const task = tasks.find(id);
  if (!task) return fail("not_found", "no such task");
  if (task.completedAt) return ok(task);
  const completedAt = now.toISOString();
  tasks.markCompleted(id, completedAt);
  return ok({ ...task, completedAt });
}
