#!/usr/bin/env node
import { mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { join } from "node:path";

const [site] = process.argv.slice(2);
if (!site) {
  console.error("usage: node tools/sync-docs.mjs <ingrest-site checkout>");
  process.exit(2);
}

const pages = {
  "ingrest-install": ["start/install", "start/access", "start/first-steps", "reference/cli"],
  "ingrest-sites": [
    "sites/sites",
    "sites/certificates",
    "sites/shield",
    "apps/deploy",
    "apps/containers",
    "apps/library",
    "apps/postgresql",
  ],
  "ingrest-ops": [
    "data/backups",
    "data/alerts",
    "data/monitoring",
    "security/updates",
    "security/vulnerabilities",
    "security/firewall",
    "security/outbound",
    "security/runtime",
    "security/audit",
    "server/api",
    "server/nodes",
    "server/maintenance",
    "start/access",
    "reference/cli",
  ],
};

const origin = "https://ingrest.com";

function convert(src, page, known) {
  const fm = src.match(/^---\n([\s\S]*?)\n---\n/);
  if (!fm) throw new Error(`${page}: no frontmatter`);
  const title = fm[1].match(/^title:\s*(.+)$/m)?.[1].trim();
  if (!title) throw new Error(`${page}: no title`);
  let body = src.slice(fm[0].length);
  body = body.replace(/^import .*\n/gm, "");
  body = body.replace(/^\s*<\/?Steps>\s*$/gm, "");
  body = body.replace(/^(\s*```\w+)\s+title="[^"]*"/gm, "$1");
  body = body.replace(/<Aside(?:\s+type="(\w+)")?(?:\s+title="([^"]*)")?\s*>([\s\S]*?)<\/Aside>/g, (_, type, label, text) => {
    const head = label || (type ? type[0].toUpperCase() + type.slice(1) : "Note");
    const lines = text.trim().split("\n").map((l) => `> ${l.trim()}`.trimEnd());
    lines[0] = `> **${head}:** ${lines[0].slice(2)}`;
    return lines.join("\n");
  });
  body = body.replace(/\]\((\/docs\/[^)\s]*)\)/g, (_, path) => {
    const target = path.replace(/^\/docs\//, "").replace(/\/(#.*)?$/, "");
    return known.has(target) ? `](${target.split("/").pop()}.md)` : `](${origin}${path})`;
  });
  const left = body.match(/<[A-Z][A-Za-z]*[\s/>]/);
  if (left) throw new Error(`${page}: unconverted component ${left[0]}`);
  body = body.replace(/\n{3,}/g, "\n\n").trim();
  return `# ${title}\n\n> Ingrest docs. Online: ${origin}/docs/${page}/\n\n${body}\n`;
}

for (const [skill, list] of Object.entries(pages)) {
  const out = join("skills", skill, "references");
  await rm(out, { recursive: true, force: true });
  await mkdir(out, { recursive: true });
  for (const page of list) {
    const src = await readFile(join(site, "src/content/docs/en/docs", `${page}.mdx`), "utf8");
    await writeFile(join(out, `${page.split("/").pop()}.md`), convert(src, page, new Set(list)));
  }
  console.log(`${skill}: ${list.length} pages`);
}
