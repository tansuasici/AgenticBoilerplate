import type { Db } from "../db.ts";

export type Task = {
  id: string;
  listId: string;
  title: string;
  createdAt: string;
  completedAt: string | null;
};

const COLUMNS =
  "id, list_id AS listId, title, created_at AS createdAt, completed_at AS completedAt";

export function taskRepository(db: Db) {
  return {
    insert(task: Task): void {
      db.prepare(
        "INSERT INTO tasks (id, list_id, title, created_at, completed_at) VALUES (?, ?, ?, ?, ?)",
      ).run(task.id, task.listId, task.title, task.createdAt, task.completedAt);
    },
    find(id: string): Task | undefined {
      return db.prepare(`SELECT ${COLUMNS} FROM tasks WHERE id = ?`).get(id) as Task | undefined;
    },
    inList(listId: string): Task[] {
      return db
        .prepare(`SELECT ${COLUMNS} FROM tasks WHERE list_id = ? ORDER BY created_at`)
        .all(listId) as Task[];
    },
    markCompleted(id: string, completedAt: string): void {
      db.prepare("UPDATE tasks SET completed_at = ? WHERE id = ?").run(completedAt, id);
    },
  };
}

export type TaskRepository = ReturnType<typeof taskRepository>;
