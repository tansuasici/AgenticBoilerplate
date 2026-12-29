# Development rules

How code is written in this project: what to do, what not to do, and why. Each rule is specific to this project and can be checked in a diff. General good practice belongs in the kits, and anything a formatter or linter enforces belongs in its config.

## Structure

Each feature folder in `src/` (`lists`, `tasks`, `reminders`) holds:

- `routes.ts`: matches requests, reads the body, calls a use case or a repository read, sends the answer. It builds the repositories from `Db`.
- `<verb>-<noun>.ts`: one use case per change. It takes repositories and plain values and returns a `Result`. It imports only types from repositories, its own feature's or another's.
- `repository.ts`: the feature's SQL.

Shared: `src/http.ts` (body reading, responses, status codes), `src/result.ts` (error codes), `src/db.ts` (schema). `src/app.ts` collects each feature's routes.

## Do

- Put every change to data in a use case that returns a `Result`, so it can be tested without HTTP (`src/tasks/complete-task.ts`). Plain reads may go from the route to the repository (`src/lists/routes.ts`).
- Take body values as `unknown` and validate them in the use case, because `readBody` checks only that the body parses to an object (`src/lists/create-list.ts`).
- Check the input before looking anything up, so bad input answers 400 whether or not the record exists (`src/tasks/create-task.ts`).
- Report expected failures with `fail()` and answer with `sendResult`, which maps the code to a status. A new code goes in both `ErrorCode` (`src/result.ts`) and `STATUS` (`src/http.ts`).
- Keep SQL in `repository.ts` (the schema in `src/db.ts`) and pass values as `?` parameters. Only fixed column lists are interpolated (`src/tasks/repository.ts`).
- Alias columns to camelCase when reading, because rows are returned to the clients as they are (`COLUMNS` in `src/lists/repository.ts`).
- Keep use cases synchronous. `createList` relies on nothing running between its duplicate check and its insert.

## Don't

- Don't add a runtime dependency or a framework without approval. Node's built-ins cover what the API does today.
- Don't change an existing table by editing its `CREATE TABLE`. It has no effect on an existing database; agree on a migration first.
- Don't add sign-in or session handling here. The gateway does it.
- Don't rename or remove a path, response field or error code without approval. The mobile app and web client depend on them.

## Adding something new

**An endpoint on an existing feature** (copy completing a task):

1. A use case file, if it changes data (`src/tasks/complete-task.ts`).
2. A method in `repository.ts` for new SQL.
3. The route in `routes.ts`.
4. A test beside the use case, and a row in the table in `README.md`.

**A new feature** (copy `src/reminders/`, but add tests): the table in `src/db.ts`, then `repository.ts`, the use case, `routes.ts`, and register the routes in `src/app.ts`.

## Tests

Test use cases with `node:test`, in a `*.test.ts` file in the feature folder. Use a real database from `openDb(":memory:")`, not a mocked repository, and pass a fixed `now` (`src/lists/create-list.test.ts`). Cover the success case and the failures the change adds.

Current gaps: reminders have no tests, several failure cases in tasks are untested, and nothing tests routes or `src/http.ts`. Check those by running the server.

## Not settled

- **Unknown list.** `POST /lists/:id/tasks` answers `not_found`; `GET /lists/:id/tasks` answers 200 with `[]`. Until decided, new endpoints answer `not_found`; leave the GET alone, since clients may rely on it.
- **Current time.** `createList`, `createTask` and `completeTask` take `now: Date`; `createReminder` calls `Date.now()`. Use the parameter in new code.
- **Time format.** `createdAt` and `completedAt` are ISO 8601 strings; `remindAt` is Unix seconds. Keep existing fields as they are. Assumption: new fields use ISO 8601.
