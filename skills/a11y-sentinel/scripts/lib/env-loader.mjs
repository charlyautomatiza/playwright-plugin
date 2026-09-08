import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

function parseValue(value) {
  const trimmed = value.trim();
  if (trimmed.startsWith('"') && trimmed.endsWith('"')) {
    return trimmed.slice(1, -1)
      .replaceAll(String.raw`\n`, '\n')
      .replaceAll(String.raw`\"`, '"');
  }
  if (trimmed.startsWith("'")) return trimmed.slice(1, -1);
  const commentIndex = trimmed.indexOf(' #');
  return commentIndex === -1 ? trimmed : trimmed.slice(0, commentIndex).trimEnd();
}

export function parseEnvFile(file) {
  const values = {};
  for (const line of fs.readFileSync(file, 'utf8').split(/\r?\n/u)) {
    const separator = line.indexOf('=');
    if (separator === -1) continue;
    let key = line.slice(0, separator).trim();
    if (key.startsWith('export ')) key = key.slice('export '.length).trim();
    if (/^[A-Za-z_]\w*$/u.test(key)) values[key] = parseValue(line.slice(separator + 1));
  }
  return values;
}

export function orderedEnvFiles(target, nodeEnv = process.env.NODE_ENV || 'test') {
  const environment = ['test', 'development', 'production'].includes(nodeEnv) ? nodeEnv : 'test';
  const names = ['.env', `.env.${environment}`, '.env.local', `.env.${environment}.local`];
  return [...new Set(names)]
    .map(name => path.join(target, name))
    .filter(file => fs.existsSync(file));
}

export function loadEnv(target, baseEnv = process.env) {
  const env = { ...baseEnv };
  const files = orderedEnvFiles(target);
  for (const file of files) Object.assign(env, parseEnvFile(file));
  return { env, files: files.map(file => path.basename(file)) };
}

export function discoverRequiredKeys(target) {
  const keys = new Set();
  const visit = directory => {
    if (!fs.existsSync(directory)) return;
    for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
      const file = path.join(directory, entry.name);
      if (entry.isDirectory()) visit(file);
      else if (/\.(?:spec|test)\.[cm]?[jt]s$|\.[cm]?[jt]s$/u.test(entry.name)) {
        const source = fs.readFileSync(file, 'utf8');
        for (const match of source.matchAll(/process\.env(?:\.([A-Z][A-Z0-9_]*)|\[['"]([A-Z][A-Z0-9_]*)['"]\])/gu)) {
          keys.add(match[1] || match[2]);
        }
      }
    }
  };
  visit(path.join(target, 'tests'));
  return [...keys].sort((left, right) => left.localeCompare(right));
}

function printDiagnostics(target) {
  const loaded = loadEnv(target);
  const required = discoverRequiredKeys(target);
  const missing = required.filter(key => !loaded.env[key]);
  for (const file of loaded.files) console.log(`INFO: env file detected: ${file}`);
  if (loaded.files.length === 0) console.log('WARN: no supported .env file detected');
  if (missing.length > 0) {
    console.error(`ERROR: missing required environment variables for a11y run: ${missing.join(', ')}`);
    console.error(`INFO: inspected env files: ${loaded.files.length ? loaded.files.join(', ') : 'none'}`);
    process.exitCode = 2;
  }
  console.log('INFO: env diagnostics never print environment values');
}

function runWithEnv(target, command, args) {
  const { env } = loadEnv(target);
  const child = spawn(command, args, { cwd: target, env, stdio: 'inherit' });
  child.on('exit', code => { process.exitCode = code ?? 1; });
  child.on('error', error => { console.error(`ERROR: unable to start ${command}: ${error.message}`); process.exitCode = 1; });
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
export default function main(argv = process.argv.slice(2)) {
  const [mode, target, ...args] = argv;
  if (!target || !fs.existsSync(target)) {
    console.error('ERROR: target project directory is required');
    process.exit(2);
  }
  if (mode === '--diagnose') printDiagnostics(path.resolve(target));
  else if (mode === '--run' && args[0]) runWithEnv(path.resolve(target), args[0], args.slice(1));
  else {
    console.error('ERROR: usage: env-loader.mjs --diagnose <target> | --run <target> <command> [args...]');
    process.exit(5);
  }
}

if (isMain) main();
