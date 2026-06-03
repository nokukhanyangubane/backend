#!/usr/bin/env node
// Run this ONCE to generate the bcrypt hashes for the SQL seed:
//   node seed-hashes.js
//
// Then copy the outputs into schema.sql where it says PLACEHOLDER_*_HASH

const bcrypt = require('bcryptjs');

const passwords = [
  { label: 'Admin@123   (admin)',   password: 'Admin@123' },
  { label: 'Staff@123   (staff)',   password: 'Staff@123' },
  { label: 'Student@123 (student)', password: 'Student@123' },
];

(async () => {
  console.log('\n=== Bcrypt hashes for schema.sql seed ===\n');
  for (const { label, password } of passwords) {
    const hash = await bcrypt.hash(password, 10);
    console.log(`${label}:\n  ${hash}\n`);
  }
})();
