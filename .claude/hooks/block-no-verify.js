// PreToolUse hook: blocks shell commands that skip Git's safety checks.
const chunks = [];
process.stdin.on("data", (c) => chunks.push(c));
process.stdin.on("end", () => {
  let command = "";
  try {
    command =
      JSON.parse(Buffer.concat(chunks).toString()).tool_input?.command ?? "";
  } catch {
    process.exit(0);
  }

  // --no-verify anywhere in the command.
  const noVerify = /(^|\s)--no-verify(\s|=|$)/.test(command);

  // git commit with -n, alone or combined with other short flags (-n, -an, -nm).
  const commitN = command
    .split(/&&|\|\||;|\|/)
    .some(
      (part) =>
        /\bgit\b.*\bcommit\b/.test(part) &&
        /(^|\s)-[a-zA-Z]*n[a-zA-Z]*(\s|$)/.test(
          part.slice(part.search(/\bcommit\b/))
        )
    );

  if (noVerify || commitN) {
    process.stderr.write(
      "Blocked: this command skips the Git pre-commit checks (--no-verify or git commit -n). " +
        "Those checks run Prettier, ESLint and the LWC tests. Fix what they report instead of skipping them.\n"
    );
    process.exit(2);
  }
  process.exit(0);
});
