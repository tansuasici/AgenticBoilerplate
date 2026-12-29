# Task API

A small HTTP API for shared to-do lists. The mobile app and the web client both use it.

    npm install
    npm run dev

It listens on port 3000 and stores its data in `tasks.db`. Set `PORT` or `DATABASE_PATH` to change that.

| Request | Body |
|---|---|
| `POST /lists` | `{ "name": "Groceries" }` |
| `GET /lists` | |
| `POST /lists/:id/tasks` | `{ "title": "Milk" }` |
| `GET /lists/:id/tasks` | |
| `POST /tasks/:id/complete` | |
| `POST /tasks/:id/reminders` | `{ "remindAt": 1767225600 }` |
