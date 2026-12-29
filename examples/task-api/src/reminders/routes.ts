import type { Db } from "../db.ts";
import { readBody, sendResult, type Route } from "../http.ts";
import { taskRepository } from "../tasks/repository.ts";
import { createReminder } from "./create-reminder.ts";
import { reminderRepository } from "./repository.ts";

export function reminderRoutes(db: Db): Route[] {
  const reminders = reminderRepository(db);
  const tasks = taskRepository(db);
  return [
    {
      method: "POST",
      pattern: /^\/tasks\/([^/]+)\/reminders$/,
      handler: async (req, res, taskId) => {
        const body = await readBody(req);
        sendResult(res, createReminder(reminders, tasks, taskId, body.remindAt), 201);
      },
    },
  ];
}
