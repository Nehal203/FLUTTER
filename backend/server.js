import express from "express";
import mongoose from "mongoose";
import cors from "cors";
import multer from "multer";
import path from "path";
import { fileURLToPath } from "url";
import { dirname } from "path";
import fs from "fs";
import { log } from "console";

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const app = express();
app.use(cors());
app.use(express.json());

const uploadsDir = path.join(__dirname, "uploads");
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir);
  console.log("📁 Created uploads folder");
}

app.use("/uploads", express.static(uploadsDir));

app.get("/health", (req, res) => res.json({ ok: true }));

mongoose
  .connect(
    "mongodb+srv://nehalshivaurica01:RrB$6iVwD.rYPFh@cluster0.dkmmwcm.mongodb.net/appdb?retryWrites=true&w=majority&appName=Cluster0"
  )
  .then(() => console.log("✅ MongoDB connected"))
  .catch((err) => console.log("❌ MongoDB connection error:", err.message));

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadsDir),
  filename: (req, file, cb) =>
    cb(null, Date.now() + path.extname(file.originalname)),
});
const upload = multer({ storage });

/* =============================
   📌 SCHEMAS & MODELS
============================= */

// PDF Schema
const pdfSchema = new mongoose.Schema({
  title: String,
  subject: String,
  file: String,
  uploadedAt: { type: Date, default: Date.now },
});
const PDF = mongoose.model("PDF", pdfSchema);

// Assignment Schema
const assignmentSchema = new mongoose.Schema({
  title: { type: String, required: true },
  subject: { type: String, required: true },
  due: { type: String, required: true },
  file: { type: String, required: true },
  createdAt: { type: Date, default: Date.now },
});
const Assignment = mongoose.model("Assignment", assignmentSchema);

// Notification Schema
const notificationSchema = new mongoose.Schema({
  message: { type: String, required: true },
  due: { type: String, default: "" },
  createdAt: { type: Date, default: Date.now },
});
const Notification = mongoose.model("Notification", notificationSchema);

// Submission Schema
const submissionSchema = new mongoose.Schema({
  assignmentId: String,
  enrollment: String,
  name: String,
  file: String,
  submittedAt: { type: Date, default: Date.now },
});
const Submission = mongoose.model("Submission", submissionSchema);

// Event Schema ✅
const eventSchema = new mongoose.Schema({
  title: { type: String, required: true },
  description: { type: String, default: "" },
  date: { type: String, required: true },
  createdAt: { type: Date, default: Date.now },
});
const Event = mongoose.model("Event", eventSchema);

/* =============================
   📌 ROUTES
============================= */

// Upload PDF
app.post("/upload", upload.single("pdf"), async (req, res) => {
  try {
    if (!req.file) return res.status(400).json({ error: "No file uploaded" });

    const { title = "", subject = "" } = req.body;
    const newPDF = await PDF.create({
      title,
      subject,
      file: req.file.filename,
    });
    console.log("📥 PDF saved:", newPDF._id);

    const notif = await Notification.create({
      message: `New PDF uploaded: ${title} (${subject})`,
      due: "",
    });
    console.log("🔔 Notification saved:", notif._id);

    res.json({
      message: "File uploaded successfully",
      data: newPDF,
      notification: notif,
    });
  } catch (err) {
    console.error("Upload error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Get PDFs
app.get("/pdfs", async (req, res) => {
  try {
    const pdfs = await PDF.find().sort({ uploadedAt: -1 });
    res.json(pdfs);
  } catch (err) {
    console.error("PDF fetch error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Create Assignment
app.post("/assignments", async (req, res) => {
  try {
    console.log("➡️  POST /assignments body:", req.body);
    const { title, subject, due, file } = req.body;
    if (!title || !subject || !due || !file) {
      return res
        .status(400)
        .json({ error: "Missing fields (title, subject, due, file)" });
    }

    const newAssignment = await Assignment.create({
      title,
      subject,
      due,
      file,
    });
    const notification = await Notification.create({
      message: `New Assignment: ${title} (${subject})`,
      due,
    });

    console.log("✅ Assignment saved:", newAssignment._id);
    console.log("🔔 Notification saved:", notification._id);

    res.json({
      message: "Assignment saved & Notification sent",
      data: newAssignment,
      notification,
    });
  } catch (err) {
    console.error("Assignment error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Get Assignments
app.get("/assignments", async (req, res) => {
  try {
    const assignments = await Assignment.find().sort({ createdAt: -1 });
    res.json(assignments);
  } catch (err) {
    console.error("Assignments fetch error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Get Notifications
app.get("/notifications", async (req, res) => {
  try {
    console.log("➡️  GET /notifications");
    const notifications = await Notification.find().sort({ createdAt: -1 });
    res.json(notifications);
  } catch (err) {
    console.error("Notifications fetch error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Clear Notifications
app.post("/notifications/clear", async (req, res) => {
  await Notification.deleteMany({});
  res.json({ ok: true });
});

// Seed Notification
app.post("/seed-notification", async (req, res) => {
  const n = await Notification.create({
    message: "Test notification",
    due: "Tomorrow",
  });
  res.json(n);
});

// Submissions
app.post("/submissions", async (req, res) => {
  try {
    const newSubmission = await Submission.create(req.body);
    res.json({ message: "Submission saved", data: newSubmission });
  } catch (err) {
    console.error("Submission error:", err);
    res.status(500).json({ error: err.message });
  }
});

app.get("/submissions", async (req, res) => {
  try {
    const submissions = await Submission.find().sort({ submittedAt: -1 });
    res.json(submissions);
  } catch (err) {
    console.error("Submissions fetch error:", err);
    res.status(500).json({ error: err.message });
  }
});

app.get("/submissions/:assignmentId", async (req, res) => {
  try {
    const submissions = await Submission.find({
      assignmentId: req.params.assignmentId,
    }).sort({ submittedAt: -1 });
    res.json(submissions);
  } catch (err) {
    console.error("Submissions by assignment error:", err);
    res.status(500).json({ error: err.message });
  }
});

/* =============================
   📌 EVENTS ROUTES ✅
============================= */

// Add Event
app.post("/events", async (req, res) => {
  try {
    console.log("Request received")
    const { title, description, date } = req.body;
    if (!title || !date) {
      return res.status(400).json({ error: "Missing title or date" });
    }
    const newEvent = await Event.create({ title, description, date });
    res.json({ message: "Event added", data: newEvent });
  } catch (err) {
    console.error("Event error:", err);
    res.status(500).json({ error: err.message });
  }
});

// Get Events
app.get("/events", async (req, res) => {
  try {
    const events = await Event.find().sort({ createdAt: -1 });
    res.json(events);
  } catch (err) {
    console.error("Events fetch error:", err);
    res.status(500).json({ error: err.message });
  }
});

/* =============================
   📌 DEFAULT HANDLER
============================= */
app.use((req, res) => res.status(404).json({ error: "Route not found" }));

/* =============================
   📌 SERVER START
============================= */
const HOST = "0.0.0.0";
const PORT = 5000;
app.listen(PORT, HOST, () =>
  console.log(`🚀 Server running on http://192.168.1.4:${PORT}`)
);
