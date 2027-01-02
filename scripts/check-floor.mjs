#!/usr/bin/env node
/*
 * check-floor - does a package linted ABOVE the release it promises still
 * parse at that release?
 *
 * "Runs on" in .github/packages.json is what a reader goes by, and `syntax` is
 * the release abaplint checks the package's branch at. The branch build keeps
 * the first honest as long as `syntax` is not the higher of the two. Where it
 * is - src/10 runs from 7.40 SP08 and is linted at 7.51, because src/10/02 is
 * ABAP Cloud code that needs it - a 7.51 statement in any other class of the
 * package passed every run and broke on the system the README names.
 *
 * Such a package says so with a `floor`:
 *
 *   "floor": { "syntax": "v740sp08", "without": ["10/02"] }
 *
 * `syntax` is the release "Runs on" promises, `without` the directories under
 * src/ that need the newer one. This check lints the rest at the floor, with
 * every rule of abaplint.jsonc. A package linted above its "Runs on" without a
 * `floor` fails, and so does a `floor` that names another release than "Runs
 * on" or a directory that is gone.
 *
 * A `floor` ABOVE `syntax` is the ordinary case and needs nothing: there the
 * technology sets the release, not the ABAP (src/03 and the other RAP
 * packages). On a generated branch the same script checks what is left.
 *
 * Needs the network, like `npm run lint`: abaplint clones its dependencies.
 * Usage: node scripts/check-floor.mjs   (from the repository root)
 */
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { parseJsonc } from './lib/parse-jsonc.mjs';
import { release } from './lib/read-packages.mjs';

const ROOT = process.cwd();
const CONFIG = '.abaplint-floor.json';

// "v740sp08" -> 740.08, the number release( ) gives for "≥ 7.40 SP08"
function versionNumber(syntax) {
  const m = /^v(\d{3})(?:sp(\d\d))?$/.exec(syntax);
  if (!m) throw new Error(`"${syntax}" is no abaplint release this check can compare`);
  return Number(m[1]) + (m[2] ? Number(m[2]) / 100 : 0);
}

const packages = JSON.parse(fs.readFileSync(path.join(ROOT, '.github/packages.json'), 'utf8'))
  .filter((p) => fs.existsSync(path.join(ROOT, 'src', p.dir)));

const errors = [];
const toLint = [];
for (const p of packages) {
  const promised = release(p.runsOn);
  if (!p.floor) {
    if (versionNumber(p.syntax) > promised.num) {
      errors.push(`src/${p.dir} runs on ${promised.label} and is linted at ${p.syntax}: nothing checks the promise - `
        + 'lower `syntax`, or add a `floor` that names what needs the newer release');
    }
    continue;
  }
  if (versionNumber(p.floor.syntax) !== promised.num) {
    errors.push(`src/${p.dir}: floor.syntax is ${p.floor.syntax}, "Runs on" says ${promised.label}`);
  }
  for (const dir of p.floor.without) {
    if (!dir.startsWith(`${p.dir}/`) || !fs.existsSync(path.join(ROOT, 'src', dir))) {
      errors.push(`src/${p.dir}: floor.without names "${dir}", which is no directory of the package`);
    }
  }
  toLint.push(p);
}
if (errors.length) {
  for (const e of errors) console.log(`ERROR ${e}`);
  process.exit(1);
}

const base = parseJsonc(fs.readFileSync(path.join(ROOT, 'abaplint.jsonc'), 'utf8'));
let failed = false;
for (const p of toLint) {
  const config = {
    ...base,
    global: {
      ...base.global,
      files: [p.dir, ...p.shared].map((dir) => `/src/${dir}/**/*.*`),
      exclude: [...(base.global.exclude ?? []), ...p.floor.without.map((dir) => `/src/${dir}/`)],
    },
    syntax: { ...base.syntax, version: p.floor.syntax },
  };
  console.log(`check-floor: src/${p.dir} at ${p.floor.syntax}, without ${p.floor.without.map((d) => `src/${d}`).join(', ')}`);
  fs.writeFileSync(path.join(ROOT, CONFIG), JSON.stringify(config, null, 2));
  try {
    const run = spawnSync(process.execPath, [path.join(ROOT, 'node_modules/@abaplint/cli/abaplint'), CONFIG],
      { cwd: ROOT, stdio: 'inherit' });
    if (run.status !== 0) failed = true;
  } finally {
    fs.rmSync(path.join(ROOT, CONFIG), { force: true });
  }
}
process.exit(failed ? 1 : 0);
