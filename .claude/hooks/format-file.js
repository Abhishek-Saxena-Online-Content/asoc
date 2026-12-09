// PostToolUse hook: formats the file Claude just edited or created with Prettier.
const { execFileSync } = require("node:child_process");
const path = require("node:path");
const fs = require("node:fs");

const chunks = [];
process.stdin.on("data", (c) => chunks.push(c));
process.stdin.on("end", () => {
  let filePath = "";
  try {
    filePath =
      JSON.parse(Buffer.concat(chunks).toString()).tool_input?.file_path ?? "";
  } catch {
    process.exit(0);
  }

  const projectDir = process.env.CLAUDE_PROJECT_DIR || process.cwd();
  const prettier = path.join(projectDir, "node_modules", ".bin", "prettier");
  const relative = path.relative(projectDir, filePath);

  // Only files inside this project, and only when Prettier is installed.
  if (
    !filePath ||
    relative.startsWith("..") ||
    path.isAbsolute(relative) ||
    !fs.existsSync(prettier)
  ) {
    process.exit(0);
  }

  try {
    // --ignore-unknown skips file types Prettier does not handle; .prettierignore is respected.
    execFileSync(prettier, ["--write", "--ignore-unknown", filePath], {
      cwd: projectDir,
      stdio: ["ignore", "ignore", "pipe"]
    });
  } catch (error) {
    const message = (error.stderr?.toString() || error.message).trim();
    process.stdout.write(
      JSON.stringify({
        systemMessage: `Prettier could not format ${relative}:\n${message}`
      })
    );
  }
  process.exit(0);
});
