// Menghasilkan docs/database_schema.sql dan docs/database_schema.mmd dari database AKTIF.
// Pemakaian (dari folder server/): DATABASE_URL=... node scripts/export-schema.js
const fs = require('fs');
const path = require('path');

const Q_COLUMNS = `
SELECT c.relname AS tabel, a.attnum, a.attname AS kolom,
       format_type(a.atttypid, a.atttypmod) AS tipe, a.attnotnull AS wajib,
       pg_get_expr(d.adbin, d.adrelid) AS bawaan
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
LEFT JOIN pg_attrdef d ON d.adrelid = c.oid AND d.adnum = a.attnum
WHERE n.nspname = 'public' AND c.relkind = 'r'
ORDER BY c.relname, a.attnum`;
const Q_CONS = `
SELECT conrelid::regclass::text AS tabel, conname AS nama, contype AS jenis,
       pg_get_constraintdef(oid) AS definisi
FROM pg_constraint WHERE connamespace = 'public'::regnamespace
ORDER BY conrelid::regclass::text, contype, conname`;
const Q_INDEX = `
SELECT indexdef FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname NOT IN (SELECT conname FROM pg_constraint WHERE connamespace = 'public'::regnamespace)
ORDER BY tablename, indexname`;

const ident = (s) => (/^[a-z_][a-z0-9_]*$/.test(s) ? s : `"${s}"`);
const mermaidType = (t) => {
  const map = { 'character varying': 'varchar', integer: 'int', 'timestamp with time zone': 'timestamptz',
    'timestamp without time zone': 'timestamp', 'double precision': 'float', character: 'char' };
  const base = t.replace(/\(.*\)/, '').trim();
  return (map[base] || base).replace(/[^A-Za-z0-9_]/g, '_');
};
const cols = (def) => (def.match(/\(([^)]*)\)/) || ["", ''])[1].split(',').map((x) => x.trim().replace(/"/g, '')).filter(Boolean);

function build({ columns, constraints, indexes }) {
  const tables = {};
  for (const r of columns) (tables[r.tabel] = tables[r.tabel] || { cols: [], cons: [] }).cols.push(r);
  for (const k of constraints) if (tables[k.tabel]) tables[k.tabel].cons.push(k);
  const names = Object.keys(tables).sort();

  const pk = {}, uq = {}, fks = [];
  for (const t of names) {
    pk[t] = []; uq[t] = [];
    for (const k of tables[t].cons) {
      if (k.jenis === 'p') pk[t] = cols(k.definisi);
      if (k.jenis === 'u') uq[t].push(cols(k.definisi));
      if (k.jenis === 'f') {
        const m = k.definisi.match(/FOREIGN KEY \(([^)]+)\) REFERENCES ([\w".]+)\(([^)]+)\)(.*)/);
        if (m) fks.push({ child: t, col: m[1].replace(/"/g, ''), parent: m[2].replace(/"/g, '').replace(/^public\./, ''), multi: m[1].includes(',') });
      }
    }
  }

  // ---------- SQL (untuk database kosong) ----------
  let sql = `-- Skema basis data HitungIn (PostgreSQL), dihasilkan dari database aktif.\n-- Untuk database KOSONG. Dihasilkan: ${new Date().toISOString().slice(0, 10)}\n\n`;
  for (const t of names) {
    const lines = [];
    for (const c of tables[t].cols) {
      let tipe = c.tipe, bawaan = c.bawaan;
      if (bawaan && /^nextval\(/.test(bawaan)) { tipe = tipe === 'bigint' ? 'BIGSERIAL' : tipe === 'smallint' ? 'SMALLSERIAL' : 'SERIAL'; bawaan = null; }
      lines.push(`  ${ident(c.kolom)} ${tipe}${c.wajib && !/SERIAL$/.test(tipe) ? ' NOT NULL' : ''}${bawaan ? ' DEFAULT ' + bawaan : ''}`);
    }
    for (const k of tables[t].cons) if (['p', 'u', 'c'].includes(k.jenis)) lines.push(`  CONSTRAINT ${ident(k.nama)} ${k.definisi}`);
    sql += `CREATE TABLE IF NOT EXISTS ${ident(t)} (\n${lines.join(',\n')}\n);\n\n`;
  }
  for (const t of names) for (const k of tables[t].cons) if (k.jenis === 'f') sql += `ALTER TABLE ${ident(t)} ADD CONSTRAINT ${ident(k.nama)} ${k.definisi};\n`;
  sql += '\n';
  for (const i of indexes) sql += i.indexdef.replace(/^CREATE (UNIQUE )?INDEX /, 'CREATE $1INDEX IF NOT EXISTS ') + ';\n';

  // ---------- Mermaid ----------
  const isFkCol = (t, c) => fks.some((f) => f.child === t && f.col === c);
  let mmd = 'erDiagram\n';
  for (const t of names) {
    mmd += `  ${t} {\n`;
    for (const c of tables[t].cols) {
      const keys = [];
      if (pk[t].includes(c.kolom)) keys.push('PK');
      if (isFkCol(t, c.kolom)) keys.push('FK');
      if (!keys.includes('PK') && uq[t].some((u) => u.length === 1 && u[0] === c.kolom)) keys.push('UK');
      mmd += `    ${mermaidType(c.tipe)} ${c.kolom}${keys.length ? ' ' + keys.join(', ') : ''}\n`;
    }
    mmd += '  }\n';
  }
  const junction = [];
  for (const t of names) {
    const mine = fks.filter((f) => f.child === t && !f.multi);
    const other = tables[t].cols.filter((c) => !pk[t].includes(c.kolom) && !isFkCol(t, c.kolom));
    const wajib = (f) => (tables[t].cols.find((c) => c.kolom === f.col) || {}).wajib;
    if (mine.length === 2 && mine.every(wajib) && new Set(mine.map((f) => f.parent)).size === 2 && other.length <= 2) junction.push(t);
  }
  const notes = [];
  for (const f of fks) {
    if (f.multi) { notes.push(`FK multi-kolom dilewati: ${f.child}.${f.col}`); continue; }
    const col = tables[f.child].cols.find((c) => c.kolom === f.col);
    const satu = (pk[f.child].length === 1 && pk[f.child][0] === f.col) || uq[f.child].some((u) => u.length === 1 && u[0] === f.col);
    let sym, jenis;
    if (satu) { sym = '||--o|'; jenis = '1:1'; }
    else if (col && !col.wajib) { sym = '|o--o{'; jenis = '1:N opsional'; }
    else { sym = '||--o{'; jenis = '1:N'; }
    if (junction.includes(f.child)) jenis = 'N:M via ' + f.child;
    mmd += `  ${f.parent} ${sym} ${f.child} : "${f.col} (${jenis})"\n`;
  }
  for (const j of junction) {
    const ps = fks.filter((f) => f.child === j).map((f) => f.parent);
    notes.push(`N:M terdeteksi: ${ps[0]} <-> ${ps[1]} melalui ${j}`);
  }
  return { sql, mmd, notes, tabel: names.length, fk: fks.length };
}

async function main() {
  if (!process.env.DATABASE_URL) { console.error('Set DATABASE_URL (jangan ditampilkan di layar).'); process.exit(1); }
  const { Pool } = require('pg');
  const pool = new Pool({ connectionString: process.env.DATABASE_URL, connectionTimeoutMillis: 30000 });
  try {
    const [c, k, i] = await Promise.all([pool.query(Q_COLUMNS), pool.query(Q_CONS), pool.query(Q_INDEX)]);
    const out = build({ columns: c.rows, constraints: k.rows, indexes: i.rows });
    const dir = path.resolve(__dirname, '../../docs');
    fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(path.join(dir, 'database_schema.sql'), out.sql);
    fs.writeFileSync(path.join(dir, 'database_schema.mmd'), out.mmd);
    console.log(`Tabel: ${out.tabel}, kunci asing: ${out.fk}`);
    out.notes.forEach((n) => console.log('-', n));
    console.log('Ditulis: docs/database_schema.sql dan docs/database_schema.mmd');
  } finally { await pool.end(); }
}
if (require.main === module) main().catch((e) => { console.error('GAGAL:', e.code || e.message); process.exit(1); });
module.exports = { build };