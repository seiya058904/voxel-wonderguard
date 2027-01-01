// Godot 4.8 compiles and links programs synchronously on first use. Submit the
// same GLSL in parallel on its real context, skip redundant compilations for
// exact catalogue hits, and hand over each matched program once. Any unmatched
// pair falls back to compiling and linking through Godot's normal path.
const wonderPrograms = (() => {
  const sources = new WeakMap()
  const deferred = new WeakSet()
  const pairs = new WeakMap()
  const ready = new Map()
  // Compare the entire source exactly once. Store pairs of small IDs so a
  // pending program never retains a second copy of two long GLSL strings.
  const knownSources = new Map()
  let catalogue, context

  async function load(url) {
    if (!url) return
    const controller = new AbortController()
    const timer = setTimeout(() => controller.abort(), 8000)
    try {
      const file = await fetch(url, {signal:controller.signal})
      if (!file.ok) return
      const data = await new Response(file.body.pipeThrough(new DecompressionStream("gzip"))).json()
      if (data.length === 2 && data[0].length < 16000 && data[1].length <= 420) catalogue = data
    } catch {
      // The game remains playable when this optional download is unavailable.
    } finally {
      clearTimeout(timer)
    }
  }

  function submit(gl) {
    if (!catalogue) return
    const [lines, entries] = catalogue
    catalogue = null
    if (!gl.getExtension("KHR_parallel_shader_compile") || gl.isContextLost()) return
    context = gl
    let program
    try {
      for (const entry of entries) {
        program = gl.createProgram()
        if (!program) break
        const records = entry.map((row, i) => {
          const text = row.map(n => lines[n]).join("\n")
          let record = knownSources.get(text)
          if (!record) {
            const shader = gl.createShader(i === 0 ? gl.VERTEX_SHADER : gl.FRAGMENT_SHADER)
            if (!shader) throw Error("Shader allocation failed")
            record = {id:knownSources.size, shader, text, vertex:i === 0, remaining:0}
            knownSources.set(text, record)
            gl.shaderSource(shader, text)
            gl.compileShader(shader)
          }
          gl.attachShader(program, record.shader)
          return record
        })
        gl.linkProgram(program)
        const key = records[0].id + ":" + records[1].id
        for (const record of records) record.remaining++
        if (!ready.has(key)) ready.set(key, [])
        ready.get(key).push(program)
        program = null
      }
    } catch {
      if (program) gl.deleteProgram(program)
    } finally {
      for (const record of knownSources.values()) {
        gl.deleteShader(record.shader)
        record.shader = null
        if (!record.remaining) knownSources.delete(record.text)
      }
    }
  }

  function lost() {
    for (const record of knownSources.values()) record.text = null
    ready.clear()
    knownSources.clear()
    catalogue = context = null
  }

  function source(shader, text) {
    if (catalogue || ready.size || sources.has(shader)) sources.set(shader, text)
  }

  function compile(gl, shader) {
    let record = sources.get(shader)
    if (typeof record === "string" && gl === context) {
      record = knownSources.get(record)
      sources.set(shader, record)
    }
    if (gl === context && record?.remaining) {
      deferred.add(shader)
      return
    }
    deferred.delete(shader)
    gl.compileShader(shader)
  }

  function shaderParam(gl, shader, pname) {
    if (pname === gl.COMPILE_STATUS && deferred.has(shader)) return 1
    return gl.getShaderParameter(shader, pname)
  }

  function attach(program, shader) {
    if (!ready.size && !deferred.has(shader)) return
    if (!pairs.has(program)) pairs.set(program, [])
    // The very first shaders can be compiled before glCreateProgram submits
    // the catalogue. Match those sources now, the same as later shaders.
    let record = sources.get(shader)
    if (typeof record === "string") {
      record = knownSources.get(record)
      sources.set(shader, record)
    }
    pairs.get(program).push({shader, record})
  }

  function flushDeferred(gl, pair) {
    if (!pair) return
    for (const item of pair) {
      if (deferred.has(item.shader)) {
        deferred.delete(item.shader)
        gl.compileShader(item.shader)
      }
    }
  }

  function skip(gl, program) {
    flushDeferred(gl, pairs.get(program))
    pairs.delete(program)
  }

  function link(gl, program, handles) {
    const pair = pairs.get(program)
    pairs.delete(program)
    if (gl === context && pair?.length === 2 && pair[0].record && pair[1].record) {
      if (pair[1].record.vertex) pair.reverse()
      const key = pair[0].record.id + ":" + pair[1].record.id
      const items = ready.get(key)
      if (items?.length) {
        const compiled = items.pop()
        if (!items.length) ready.delete(key)
        for (const {record} of pair) {
          if (!--record.remaining) {
            knownSources.delete(record.text)
            record.text = null
          }
        }
        // Preserve Emscripten's handle and uniform bookkeeping. Godot still
        // checks the actual link result and binds all of its own uniforms.
        Object.assign(compiled, program)
        handles[program.name] = compiled
        gl.deleteProgram(program)
        return compiled
      }
    }
    flushDeferred(gl, pair)
    gl.linkProgram(program)
    return program
  }
  return {load,submit,source,compile,shaderParam,attach,link,skip,lost}
})()
