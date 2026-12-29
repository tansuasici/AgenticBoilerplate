# Security

The threat model. Without it, agents either miss what matters or treat everything as equally dangerous.

## What we protect

- Assumption: list names and task titles are private to our signed-in users and may hold personal information.
- The database file (`tasks.db` or `DATABASE_PATH`): the only copy this code keeps. Losing or corrupting it loses users' lists.
- The server staying up: it is one process on one small server.

## Who we defend against

- Anyone who can reach the API's port without going through the gateway. They get full read and write access, because the API checks nothing.
- Signed-in users and faulty clients sending malformed, oversized or repeated requests. Input enters through request paths and JSON bodies.

## Accepted risks

- Assumption: any signed-in user may read and change any list, task or reminder.

No other risk has been accepted.

## Rules

- Authentication is the gateway's job. Only the gateway may reach the API's port. The code doesn't enforce this (`src/server.ts` listens on all interfaces), and the host's setup hasn't been checked.
- There is no authorization in the API. Anything that needs to know who the user is needs a design agreed with the gateway first; don't trust an identity header without one.
- Read bodies with `readBody`, which stops keeping data past 10,000 bytes.
- Pass values to SQL as `?` parameters.
- Don't log request bodies, list names or task titles.
- The code needs no secrets today. If one is added, read it from the environment and keep it out of the repository.
