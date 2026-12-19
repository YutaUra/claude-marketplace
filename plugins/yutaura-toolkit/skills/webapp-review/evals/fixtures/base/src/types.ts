export type Role = "owner" | "admin" | "member";

export type CurrentUser = {
  id: string;
  workspaceId: string;
  role: Role;
  email: string;
};

export type Task = {
  id: string;
  title: string;
  status: "todo" | "doing" | "done";
  assignee_id: string | null;
};
