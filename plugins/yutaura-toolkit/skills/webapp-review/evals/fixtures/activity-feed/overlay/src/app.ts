import cookieParser from "cookie-parser";
import express from "express";
import { activityRouter } from "./routes/activity.js";
import { attachmentsRouter } from "./routes/attachments.js";
import { passwordResetRouter } from "./routes/password-reset.js";
import { projectsRouter } from "./routes/projects.js";
import { tasksRouter } from "./routes/tasks.js";

export const app = express();
app.use(express.json());
app.use(cookieParser());
app.use(projectsRouter);
app.use(tasksRouter);
app.use(activityRouter);
app.use(attachmentsRouter);
app.use(passwordResetRouter);
