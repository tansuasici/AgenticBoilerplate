import type { Db } from "../db.ts";
import { readBody, sendJson, sendResult, type Route } from "../http.ts";
import { listRepository } from "../lists/repository.ts";
import { completeTask } from "./complete-task.ts";
import { createTask } from "./create-task.ts";
import { taskRepository } from "./repository.ts";

export function taskRoutes(db: Db): Route[] {
  const tasks = taskRepository(db);
  const lists = listRepository(db);
  return [
    {
      method: "POST",
      pattern: /^\/lists\/([^/]+)\/tasks$/,
      handler: async (req, res, listId) => {
        const body = await readBody(req);
        sendResult(res, createTask(tasks, lists, listId, body.title, new Date()), 201);
      },
    },
    {
      method: "GET",
      pattern: /^\/lists\/([^/]+)\/tasks$/,
      handler: (_req, res, listId) => sendJson(res, 200, tasks.inList(listId)),
    },
    {
      method: "POST",
      pattern: /^\/tasks\/([^/]+)\/complete$/,
      handler: (_req, res, id) => sendResult(res, completeTask(tasks, id, new Date())),
    },
  ];
}
