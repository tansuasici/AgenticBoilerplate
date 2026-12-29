import { randomUUID } from "node:crypto";
import { fail, ok, type Result } from "../result.ts";
import type { List, ListRepository } from "./repository.ts";

export function createList(lists: ListRepository, name: unknown, now: Date): Result<List> {
  if (typeof name !== "string" || name.trim() === "") {
    return fail("invalid_input", "name is required");
  }
  if (lists.findByName(name.trim())) return fail("conflict", "a list with this name exists");
  const list = { id: randomUUID(), name: name.trim(), createdAt: now.toISOString() };
  lists.insert(list);
  return ok(list);
}
