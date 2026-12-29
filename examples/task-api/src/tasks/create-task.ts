import { randomUUID } from "node:crypto";
import type { ListRepository } from "../lists/repository.ts";
import { fail, ok, type Result } from "../result.ts";
import type { Task, TaskRepository } from "./repository.ts";

export function createTask(
  tasks: TaskRepository,
  lists: ListRepository,
  listId: string,
  title: unknown,
  now: Date,
): Result<Task> {
  if (typeof title !== "string" || title.trim() === "") {
    return fail("invalid_input", "title is required");
  }
  if (!lists.find(listId)) return fail("not_found", "no such list");
  const task = {
    id: randomUUID(),
    listId,
    title: title.trim(),
    createdAt: now.toISOString(),
    completedAt: null,
  };
  tasks.insert(task);
  return ok(task);
}
