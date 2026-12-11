// PreToolUse hook for the sdd-agent-org-checker agent: allows only read-only org commands.
// Allowed: one sf data query, sf org display, sf org list metadata or sf sobject describe,
// with --target-org. Everything else is blocked, including a second command hidden after
// &&, ||, ;, |, &, a newline, $( ), backticks or a redirection. Fails closed.

const ALLOWED = [
  ["data", "query"],
  ["org", "display"],
  ["org", "list", "metadata"],
  ["sobject", "describe"]
];

// Flags that write a file, load flags from elsewhere, print secrets, or name the org
// other than by --target-org.
const FORBIDDEN_FLAGS = [
  "--output-file",
  "-f",
  "--flags-dir",
  "--verbose",
  "-o"
];

function block(reason) {
  process.stderr.write(
    `Blocked: ${reason} The org checker runs one read-only command at a time: ` +
      "sf data query, sf org display, sf org list metadata or sf sobject describe, " +
      "with --target-org <alias>. Anything else belongs to the skill.\n"
  );
  process.exit(2);
}

// Splits a command into words the way a shell would, or returns an error for any
// shell operator, substitution or expansion outside single quotes.
function tokenize(command) {
  const words = [];
  let word = "";
  let inWord = false;
  let quote = null;
  for (let i = 0; i < command.length; i++) {
    const c = command[i];
    if (quote === "'") {
      if (c === "'") quote = null;
      else word += c;
      continue;
    }
    if (quote === '"') {
      if (c === '"') quote = null;
      else if (c === "$" || c === "`" || c === "\\")
        return { error: `"${c}" inside double quotes.` };
      else word += c;
      continue;
    }
    if (c === "'" || c === '"') {
      quote = c;
      inWord = true;
    } else if (c === " " || c === "\t") {
      if (inWord) words.push(word);
      word = "";
      inWord = false;
    } else if (/[;&|<>`$\\\n\r(){}*?[\]~!#]/.test(c)) {
      return {
        error: `the shell character "${c.replace(/\n|\r/, "newline")}".`
      };
    } else {
      word += c;
      inWord = true;
    }
  }
  if (quote) return { error: "an unclosed quote." };
  if (inWord) words.push(word);
  return { words };
}

const chunks = [];
process.stdin.on("data", (c) => chunks.push(c));
process.stdin.on("end", () => {
  let command;
  try {
    command = JSON.parse(Buffer.concat(chunks).toString()).tool_input?.command;
  } catch {
    block("the hook could not read the command.");
  }
  if (typeof command !== "string" || !command.trim())
    block("the hook found no command.");

  const { words, error } = tokenize(command.trim());
  if (error) block(`the command contains ${error}`);

  if (words[0] !== "sf") block("only sf commands are allowed.");

  const sub = ALLOWED.find((parts) =>
    parts.every((part, i) => words[i + 1] === part)
  );
  // The words after the subcommand must all be flags or flag values, never a further subcommand.
  const rest = sub ? words.slice(sub.length + 1) : [];
  if (!sub || (rest.length && !rest[0].startsWith("-")))
    block(`"${words.slice(0, 4).join(" ")}" is not an allowed command.`);

  for (const w of rest) {
    const flag = w.split("=")[0];
    if (FORBIDDEN_FLAGS.includes(flag))
      block(`the flag ${flag} is not allowed.`);
  }

  const i = rest.findIndex(
    (w) => w === "--target-org" || w.startsWith("--target-org=")
  );
  const alias =
    i < 0
      ? ""
      : rest[i].includes("=")
        ? rest[i].slice(rest[i].indexOf("=") + 1)
        : (rest[i + 1] ?? "");
  if (!alias || alias.startsWith("-"))
    block("--target-org <alias> is missing.");

  process.exit(0);
});
