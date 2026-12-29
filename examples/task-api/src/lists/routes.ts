import type { Db } from "../db.ts";
import { readBody, sendJson, sendResult, type Route } from "../http.ts";
import { createList } from "./create-list.ts";
import { listRepository } from "./repository.ts";

export function listRoutes(db: Db): Route[] {
  const lists = listRepository(db);
  return [
    {
      method: "POST",
      pattern: /^\/lists$/,
      handler: async (req, res) => {
        const body = await readBody(req);
        sendResult(res, createList(lists, body.name, new Date()), 201);
      },
    },
    {
      method: "GET",
      pattern: /^\/lists$/,
      handler: (_req, res) => sendJson(res, 200, lists.all()),
    },
  ];
}
