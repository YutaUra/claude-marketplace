import cookieParser from "cookie-parser";
import express from "express";
import { attachmentsRouter } from "./routes/attachments.js";
import { passwordResetRouter } from "./routes/password-reset.js";
import { projectsRouter } from "./routes/projects.js";
import { reportsRouter } from "./routes/reports.js";
import { tasksRouter } from "./routes/tasks.js";
import { upgradeRouter } from "./routes/upgrade.js";

export const app = express();
app.use(express.json());
app.use(cookieParser());
app.use(projectsRouter);
app.use(reportsRouter);
app.use(upgradeRouter);
app.use(tasksRouter);
app.use(attachmentsRouter);
app.use(passwordResetRouter);
