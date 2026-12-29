import assert from "node:assert/strict";
import { test } from "node:test";
import { openDb } from "../db.ts";
import { createList } from "../lists/create-list.ts";
import { listRepository } from "../lists/repository.ts";
import { completeTask } from "./complete-task.ts";
import { createTask } from "./create-task.ts";
import { taskRepository } from "./repository.ts";

const now = new Date("2026-01-05T09:00:00Z");
const later = new Date("2026-01-06T09:00:00Z");

function setup() {
  const db = openDb(":memory:");
  const lists = listRepository(db);
  const list = createList(lists, "Groceries", now);
  assert.ok(list.ok);
  return { lists, tasks: taskRepository(db), listId: list.value.id };
}

test("adds a task to a list", () => {
  const { lists, tasks, listId } = setup();
  assert.ok(createTask(tasks, lists, listId, "Milk", now).ok);
  assert.equal(tasks.inList(listId)[0]?.title, "Milk");
});

test("rejects a task for an unknown list", () => {
  const { lists, tasks } = setup();
  const result = createTask(tasks, lists, "nope", "Milk", now);
  assert.equal(result.ok === false && result.code, "not_found");
});

test("completing twice keeps the first time", () => {
  const { lists, tasks, listId } = setup();
  const task = createTask(tasks, lists, listId, "Milk", now);
  assert.ok(task.ok);
  completeTask(tasks, task.value.id, now);
  const again = completeTask(tasks, task.value.id, later);
  assert.equal(again.ok && again.value.completedAt, now.toISOString());
});
