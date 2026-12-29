# Development rules

How code is written in this project: what to do, what not to do, and why. Each rule is specific to this project and can be checked in a diff. General good practice belongs in the kits, and anything a formatter or linter enforces belongs in its config.

## Structure

{{FILL: each layer, package or folder that matters, what belongs in it, and what it may depend on}}

## Do

{{FILL: one rule per line with the reason and an example file, such as "Return errors as `Result`, because handlers map them to status codes (`src/Orders/CreateOrder.cs`)"}}

## Don't

{{FILL: one rule per line with the reason and what to do instead}}

## Adding something new

{{FILL: for the one to three most common kinds of change here, the files to create or touch, in order, and an existing example to copy}}

## Tests

{{FILL: what needs a test, which kind, where it goes, and what is never mocked}}

## Not settled

{{FILL: decisions that are still open, and places where the code does the same thing in two ways, with what to do until the team decides; or "None."}}
