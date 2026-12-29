import type { Db } from "../db.ts";

export type List = { id: string; name: string; createdAt: string };

const COLUMNS = "id, name, created_at AS createdAt";

export function listRepository(db: Db) {
  return {
    insert(list: List): void {
      db.prepare("INSERT INTO lists (id, name, created_at) VALUES (?, ?, ?)").run(
        list.id,
        list.name,
        list.createdAt,
      );
    },
    find(id: string): List | undefined {
      return db.prepare(`SELECT ${COLUMNS} FROM lists WHERE id = ?`).get(id) as List | undefined;
    },
    findByName(name: string): List | undefined {
      return db.prepare(`SELECT ${COLUMNS} FROM lists WHERE name = ?`).get(name) as
        | List
        | undefined;
    },
    all(): List[] {
      return db.prepare(`SELECT ${COLUMNS} FROM lists ORDER BY name`).all() as List[];
    },
  };
}

export type ListRepository = ReturnType<typeof listRepository>;
