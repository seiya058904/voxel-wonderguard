// Offline catalogue replay, not a GPU benchmark.
// node --expose-gc tools/programs_test.js [build/site/programs.bin]
const assert = require("node:assert/strict")
const fs = require("node:fs")
const zlib = require("node:zlib")
const implementation = fs.readFileSync(__dirname + "/../website/programs.js", "utf8")
const make = new Function(implementation + "\nreturn wonderPrograms")
// Repeated sources, different pairings and duplicate programs.
const fixture = [["vert a","vert b","frag c","frag d"],
  [[[0],[2]],[[1],[2]],[[1],[3]],[[0],[2]]]]

function heap() {
  if (!global.gc) return
  global.gc()
  return Math.round(process.memoryUsage().heapUsed / 10485.76) / 100
}

async function replay(packed, parallel = true) {
  const [lines, entries] = JSON.parse(zlib.gunzipSync(packed))
  const api = make()
  let links = 0, compiles = 0, hits = 0
  const gl = {
    getExtension: () => parallel,
    isContextLost: () => false,
    createProgram: () => ({}), createShader: () => ({}),
    attachShader() {}, deleteShader() {}, shaderSource() {},
    compileShader() { compiles++ },
    linkProgram() { links++ },
    deleteProgram() { hits++ },
    COMPILE_STATUS: 0x8b81,
    getShaderParameter: () => true,
  }
  await api.load("data:application/octet-stream;base64," + packed.toString("base64"))
  const loaded = heap()
  const text = entry => entry.map(row => row.map(i => lines[i]).join("\n"))
  function compile(pair) {
    return pair.map(source => {
      const shader = gl.createShader()
      api.source(shader, source)
      api.compile(gl, shader)
      assert(api.shaderParam(gl, shader, gl.COMPILE_STATUS))
      return shader
    })
  }
  let handle = 0
  function link(shaders, skip = false) {
    const program = gl.createProgram()
    program.name = ++handle
    const table = {[handle]:program}
    for (const shader of handle % 2 ? shaders.reverse() : shaders) api.attach(program, shader)
    if (skip) api.skip(gl, program)
    const result = api.link(gl, program, table)
    assert.equal(result.name, handle)
    assert.equal(result, table[handle])
    return result !== program
  }
  const first = text(entries[0])
  const early = compile(first)
  api.submit(gl)
  const submitted = heap()
  const uniqueShaders = compiles - 2
  assert.equal(links, parallel ? entries.length : 0)
  assert.equal(link(compile([first[0],first[1] + " "])), false)
  assert.equal(link(compile(first), true), false)
  assert.equal(compiles, uniqueShaders + 6, "each fallback compiles both shaders")
  for (let i = 0; i < entries.length; i++) {
    assert.equal(link(i ? compile(text(entries[i])) : early), parallel, "entry " + i)
  }
  assert.equal(hits, parallel ? entries.length : 0)
  assert.equal(link(compile(first)), false, "all matches consumed")
  assert.equal(links, entries.length + 3)
  if (parallel) {
    assert.equal(compiles, uniqueShaders + 8, "matched sources not recompiled")
    console.log({hits, uniqueShaders, heapMiB:{loaded,submitted,consumed:heap()}})
  }
  api.lost()
}

async function startup(packed, parallel, compact, lose) {
  const api = make()
  let links = 0, queries = 0, lost = false
  const gl = {
    getExtension: () => parallel && {COMPLETION_STATUS_KHR:1},
    isContextLost: () => lost, LINK_STATUS:2,
    createProgram: () => ({}), createShader: () => ({}),
    attachShader() {}, deleteShader() {}, shaderSource() {}, compileShader() {},
    linkProgram() { links++ },
    getProgramParameter(program, key) {
      assert.equal(key, parallel ? 1 : 2)
      queries++
      if (lose) {lost=true; api.lost(); return false}
      return queries > 1 || !parallel
    }
  }
  await api.load("data:application/octet-stream;base64," + packed.toString("base64"))
  await api.prepare({getContext:()=>gl}, 2, ()=>{}, compact)
  api.submit(gl)
  assert.equal(links, parallel && !compact ? 4 : 2)
  assert.equal(queries, lose ? 1 : links + Number(parallel))
  api.lost()
}

async function run() {
  const small = zlib.gzipSync(JSON.stringify(fixture))
  await startup(small, true, false, false)
  await startup(small, false, false, false)
  await startup(small, true, true, false)
  await startup(small, true, false, true)
  await replay(small, false)
  await replay(small)
  if (process.argv[2]) await replay(fs.readFileSync(process.argv[2]))
}
run().catch(error => {console.error(error); process.exitCode = 1})
