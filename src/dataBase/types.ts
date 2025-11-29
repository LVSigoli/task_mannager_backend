import { PoolClient } from "pg";

export interface QueryParams {
  text: string;
  params?: any[];
}

export interface TransactionParams<T> {
  callback: (client: PoolClient) => Promise<T>;
}
