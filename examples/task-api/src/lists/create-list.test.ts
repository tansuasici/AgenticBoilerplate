import assert from "node:assert/strict";
import { test } from "node:test";
import { openDb } from "../db.ts";
import { createList } from "./create-list.ts";
import { listRepository } from "./repository.ts";

const now = new Date("2026-01-05T09:00:00Z");

test("creates a list with a trimmed name", () => {
  const result = createList(listRepository(openDb(":memory:")), " Groceries ", now);
  assert.ok(result.ok);
  assert.equal(result.value.name, "Groceries");
  assert.equal(result.value.createdAt, "2026-01-05T09:00:00.000Z");
});

test("rejects a blank name", () => {
  const result = createList(listRepository(openDb(":memory:")), "  ", now);
  assert.equal(result.ok === false && result.code, "invalid_input");
});

test("rejects a name that is taken", () => {
  const lists = listRepository(openDb(":memory:"));
  createList(lists, "Groceries", now);
  const result = createList(lists, "Groceries", now);
  assert.equal(result.ok === false && result.code, "conflict");
});
