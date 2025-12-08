const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 3000;
const PUBLIC_DIR = path.join(__dirname, "public");
const START_TIME = Date.now();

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
