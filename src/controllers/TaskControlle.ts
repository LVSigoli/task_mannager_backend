import { Request, Response } from "express";

// Task
import { Task } from "../dtos";

export class TaskController {
  list(req: Request, res: Response) {
    try {
      const sql = "SELECT * FROM TASKS WHERE DELETED AT IS NOT NULL";

      // const tasks: Task[] = dataBase.query(sql);
      const tasks: Task[] = [];

      if (!tasks.length) return res.status(204).json(tasks);

      return res.status(200).json(tasks);
    } catch (error) {
      console.error(error);

      return res.status(500).json({ message: "Internal server error" });
    }
  }

  findOne(req: Request, res: Response) {
    const taskId = req.params?.taskId;

    const query =
      "SELECT * FROM TASKS WHERE task_id = $1 AND DELETED AT IS NOT NULL";
  }
}
