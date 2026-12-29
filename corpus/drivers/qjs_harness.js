// Runs one benchmark of are-we-fast-yet in QuickJS. usage: qjs qjs_harness.js dir name iterations
import * as std from 'qjs:std';
const [, dir, name, count] = scriptArgs;
const modules = {};
globalThis.process = { stdout: { write: (s) => std.out.puts(s) }, exit: std.exit };
const require = (path) => {
  path = path.replace(/^\.\//, '').replace(/\.js$/, '');
  if (!modules[path]) {
    const m = (modules[path] = { exports: {} });
    new Function('module', 'exports', 'require', std.loadFile(`${dir}/${path}.js`))(m, m.exports, require);
  }
  return modules[path].exports;
};
const m = require(name);
const b = m.newInstance ? m.newInstance() : new (Object.values(m)[0])();
print(name, b.innerBenchmarkLoop(Number(count)));
