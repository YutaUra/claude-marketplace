import nodemailer from "nodemailer";

const transport = nodemailer.createTransport({
  host: process.env.SMTP_HOST,
  port: 587,
  connectionTimeout: 10_000,
  greetingTimeout: 10_000,
  socketTimeout: 10_000,
});

export async function sendMail(to: string, subject: string, text: string) {
  await transport.sendMail({ from: "no-reply@tasklane.example", to, subject, text });
}
