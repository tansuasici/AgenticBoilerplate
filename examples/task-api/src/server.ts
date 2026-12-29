import { createApp } from "./app.ts";
import { openDb } from "./db.ts";

const port = Number(process.env.PORT ?? 3000);
const db = openDb(process.env.DATABASE_PATH ?? "tasks.db");

createApp(db).listen(port, () => console.log(`Task API on http://localhost:${port}`));
