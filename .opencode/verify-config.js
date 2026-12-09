const fs = require('fs');
const config = require('./opencode.json');
const commands = Object.keys(config.command || {});
const agents = Object.keys(config.agent || {});
console.log('Commands configured:', commands.length);
console.log('Agents configured:', agents.length);
console.log('');
console.log('Verifying all command templates exist...');
let allValid = true;
for (const cmd of commands) {
  const tpl = config.command[cmd].template;
  if (tpl && tpl.includes('./commands/')) {
    const match = tpl.match(/\{file:\\.\/commands\\\/(.+)\\\}/);
    if (match) {
      const file = 'commands/' + match[1];
      const exists = fs.existsSync(file);
      if (!exists) {
        console.log('  ❌ Missing:', file);
        allValid = false;
      }
    }
  }
}
if (allValid) console.log('  ✅ All command templates reference existing files');
