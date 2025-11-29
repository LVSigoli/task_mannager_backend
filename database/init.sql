CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'task_status') THEN
        CREATE TYPE task_status AS ENUM ('todo', 'doing', 'review', 'done', 'canceled');
    END IF;
END$$;


CREATE TABLE IF NOT EXISTS projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  picture TEXT,
  code VARCHAR(10) NOT NULL UNIQUE,
  name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  picture TEXT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS task_user (
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, project_id)
);

CREATE TABLE IF NOT EXISTS tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,

  title TEXT NOT NULL,

  description TEXT,

  code VARCHAR(50) NOT NULL,

  status task_status DEFAULT 'todo',

  deleted_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),

  UNIQUE (project_id, code)
);


-- INSERTS OF MOCK DATA TO TRY SOME REQUESTS

INSERT INTO projects (code, name, picture) VALUES
('PRJ1', 'Project One', 'https://example.com/project1.png'),
('PRJ2', 'Project Two', 'https://example.com/project2.png');

-- Users
INSERT INTO users (name, email, picture) VALUES
('Alice', 'alice@example.com', 'https://example.com/alice.png'),
('Bob', 'bob@example.com', 'https://example.com/bob.png');

INSERT INTO project_user (user_id, project_id)
-- Relacionando usuários aos projetos
SELECT u.id, p.id
FROM users u, projects p
WHERE u.name = 'Alice' AND p.code = 'PRJ1'
UNION ALL
SELECT u.id, p.id
FROM users u, projects p
WHERE u.name = 'Bob' AND p.code = 'PRJ2';

-- Tasks
INSERT INTO tasks (project_id, title, description, code, status)
SELECT p.id, 'Task 1', 'Primeira tarefa do projeto', 'PRJ1-1', 'todo'
FROM projects p WHERE p.code = 'PRJ1'
UNION ALL
SELECT p.id, 'Task 2', 'Segunda tarefa do projeto', 'PRJ1-2', 'doing'
FROM projects p WHERE p.code = 'PRJ1'
UNION ALL
SELECT p.id, 'Task 1', 'Primeira tarefa do projeto', 'PRJ2-1', 'todo'
FROM projects p WHERE p.code = 'PRJ2'
UNION ALL
SELECT p.id, 'Task 2', 'Segunda tarefa do projeto', 'PRJ2-2', 'review'
FROM projects p WHERE p.code = 'PRJ2';
