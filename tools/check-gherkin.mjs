// Parses every .feature file with the official Cucumber Gherkin parser; fails on any syntax error.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
const { Parser, AstBuilder, GherkinClassicTokenMatcher } = await import('@cucumber/gherkin');
const { IdGenerator } = await import('@cucumber/messages');
const dir = process.argv[2] ?? 'tests/journeys/features';
let failed = 0, scenarios = 0;
for (const f of readdirSync(dir).filter((n) => n.endsWith('.feature'))) {
  try {
    const doc = new Parser(new AstBuilder(IdGenerator.uuid()), new GherkinClassicTokenMatcher()).parse(readFileSync(join(dir, f), 'utf8'));
    const n = doc.feature.children.filter((c) => c.scenario).length; scenarios += n;
    console.log(`ok   ${f} (${n} scenarios)`);
  } catch (e) { failed++; console.error(`FAIL ${f}: ${e.message}`); }
}
console.log(`${scenarios} scenarios, ${failed} failed files`);
process.exit(failed ? 1 : 0);
