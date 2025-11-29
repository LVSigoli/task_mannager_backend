// External Libraries
import { Pool, QueryConfig, QueryResult, QueryResultRow } from "pg";

// Types
import { QueryParams, TransactionParams } from "./types";

export const db = new Pool({
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  port: Number(process.env.DB_PORT),
});

export async function query({ text, params }: QueryParams) {
  return db.query(text, params);
}

export async function transaction<T>(params: TransactionParams<T>) {
  const { callback } = params;

  const client = await db.connect();

  try {
    await client.query("BEGIN");

    const result = await callback(client);

    await client.query("COMMIT");

    return result;
  } catch (err) {
    await client.query("ROLLBACK");

    throw err;
  } finally {
    client.release();
  }
}
