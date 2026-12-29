import type { IncomingMessage, ServerResponse } from "node:http";
import type { ErrorCode, Result } from "./result.ts";

const MAX_BODY_BYTES = 10_000;

const STATUS: Record<ErrorCode, number> = {
  invalid_input: 400,
  not_found: 404,
  conflict: 409,
};

export type Handler = (
  req: IncomingMessage,
  res: ServerResponse,
  id: string,
) => Promise<void> | void;

export type Route = { method: string; pattern: RegExp; handler: Handler };

export function sendJson(res: ServerResponse, status: number, body: unknown): void {
  res.writeHead(status, { "content-type": "application/json" });
  res.end(JSON.stringify(body));
}

export function sendResult<T>(res: ServerResponse, result: Result<T>, status = 200): void {
  if (result.ok) sendJson(res, status, result.value);
  else sendJson(res, STATUS[result.code], { error: result.code, message: result.message });
}

/** Returns an empty object when the body is missing, too large or not a JSON object. */
export async function readBody(req: IncomingMessage): Promise<Record<string, unknown>> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const chunk of req as AsyncIterable<Buffer>) {
    size += chunk.length;
    if (size <= MAX_BODY_BYTES) chunks.push(chunk);
  }
  if (size > MAX_BODY_BYTES) return {};
  try {
    const body: unknown = JSON.parse(Buffer.concat(chunks).toString("utf8"));
    return typeof body === "object" && body !== null ? (body as Record<string, unknown>) : {};
  } catch {
    return {};
  }
}
