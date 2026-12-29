import { createServer, type Server } from "node:http";
import type { Db } from "./db.ts";
import { sendJson, type Route } from "./http.ts";
import { listRoutes } from "./lists/routes.ts";
import { reminderRoutes } from "./reminders/routes.ts";
import { taskRoutes } from "./tasks/routes.ts";

export function createApp(db: Db): Server {
  const routes: Route[] = [...listRoutes(db), ...taskRoutes(db), ...reminderRoutes(db)];

  return createServer(async (req, res) => {
    const path = URL.parse(req.url ?? "/", "http://localhost")?.pathname ?? "";
    for (const route of routes) {
      const match = route.pattern.exec(path);
      if (!match || route.method !== req.method) continue;
      try {
        await route.handler(req, res, match[1] ?? "");
      } catch (error) {
        console.error(error);
        sendJson(res, 500, { error: "internal" });
      }
      return;
    }
    sendJson(res, 404, { error: "not_found", message: "no such route" });
  });
}
