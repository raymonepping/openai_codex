const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 3000;
const PUBLIC_DIR = path.join(__dirname, "public");
const START_TIME = Date.now();
const DATA_DIR = path.join(__dirname, "data");
const GOALS_FILE = path.join(DATA_DIR, "goals.json");

const mimeTypes = {
  ".html": "text/html",
  ".js": "text/javascript",
  ".css": "text/css",
  ".json": "application/json",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".svg": "image/svg+xml",
  ".ico": "image/x-icon"
};

const ensureDataDir = () => {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
};

const readGoals = () => {
  try {
    if (!fs.existsSync(GOALS_FILE)) {
      return {};
    }
    const raw = fs.readFileSync(GOALS_FILE, "utf-8");
    return raw ? JSON.parse(raw) : {};
  } catch (err) {
    console.error("Failed to read goals file:", err);
    return {};
  }
};

const writeGoals = (data) => {
  try {
    ensureDataDir();
    fs.writeFileSync(GOALS_FILE, JSON.stringify(data, null, 2));
  } catch (err) {
    console.error("Failed to write goals file:", err);
    throw err;
  }
};

const formatLocalDate = (date = new Date()) => {
  const tzOffsetMs = date.getTimezoneOffset() * 60000;
  const local = new Date(date.getTime() - tzOffsetMs);
  return local.toISOString().slice(0, 10);
};

const parseJsonBody = (req) =>
  new Promise((resolve, reject) => {
    let data = "";
    req.on("data", (chunk) => {
      data += chunk;
      if (data.length > 1_000_000) {
        reject(new Error("Payload too large"));
        req.destroy();
      }
    });
    req.on("end", () => {
      if (!data) return resolve({});
      try {
        resolve(JSON.parse(data));
      } catch (err) {
        reject(err);
      }
    });
    req.on("error", reject);
  });

const server = http.createServer((req, res) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);

  const safePath = path.normalize(req.url.split("?")[0]).replace(/^(\.\.[/\\])+/, "");
  const requestedPath = safePath === "/" ? "/index.html" : safePath;

  if (requestedPath === "/health") {
    const uptimeSeconds = (Date.now() - START_TIME) / 1000;
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok", uptime: Number(uptimeSeconds.toFixed(3)) }));
    return;
  }

  if (requestedPath.startsWith("/api/goals")) {
    const url = new URL(req.url, "http://localhost");
    const dateParam = url.searchParams.get("date") || formatLocalDate();

    if (req.method === "GET") {
      const allGoals = readGoals();
      const goalsForDay = allGoals[dateParam] || { goal1: "", goal2: "", goal3: "" };
      res.writeHead(200, { "Content-Type": "application/json" });
      res.end(JSON.stringify({ date: dateParam, goals: goalsForDay }));
      return;
    }

    if (req.method === "POST") {
      parseJsonBody(req)
        .then((body) => {
          const date = body.date || formatLocalDate();
          const goals = {
            goal1: body.goal1 || "",
            goal2: body.goal2 || "",
            goal3: body.goal3 || ""
          };
          const all = readGoals();
          all[date] = goals;
          writeGoals(all);
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ date, goals }));
        })
        .catch((err) => {
          console.error("Failed to handle POST /api/goals:", err);
          res.writeHead(500, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ error: "Unable to save goals" }));
        });
      return;
    }

    res.writeHead(405, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ error: "Method not allowed" }));
    return;
  }

  const filePath = path.join(PUBLIC_DIR, requestedPath);

  fs.stat(filePath, (err, stats) => {
    if (err || !stats.isFile()) {
      res.writeHead(404, { "Content-Type": "text/plain" });
      res.end("Not found");
      return;
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = mimeTypes[ext] || "application/octet-stream";

    fs.createReadStream(filePath)
      .on("open", () => {
        res.writeHead(200, { "Content-Type": contentType });
      })
      .on("error", () => {
        res.writeHead(500, { "Content-Type": "text/plain" });
        res.end("Server error");
      })
      .pipe(res);
  });
});

server.listen(PORT, () => {
  console.log(`Greeting app running at http://localhost:${PORT}`);
});
