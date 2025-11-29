import { Request, Response } from "express";

export function homeController(req: Request, res: Response) {
  return res.json({ message: "API funcionando 🚀" });
}
