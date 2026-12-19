import cookieParser from "cookie-parser";
import express from "express";
import { attachmentsRouter } from "./routes/attachments.js";
import { exportRouter } from "./routes/export.js";
import { passwordResetRouter } from "./routes/password-reset.js";
import { projectsRouter } from "./routes/projects.js";
import { tasksRouter } from "./routes/tasks.js";

export const app = express();
app.use(express.json());
app.use(cookieParser());
app.use(projectsRouter);
app.use(exportRouter);
app.use(tasksRouter);
app.use(attachmentsRouter);
app.use(passwordResetRouter);
