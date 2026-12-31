// Godot 4.8 compiles and links programs synchronously on first use. Submit the
// same GLSL in parallel on its real context, skip redundant compilations for
// exact catalogue hits, and hand over each matched program once. Any unmatched
// pair falls back to compiling and linking through Godot's normal path.
const wonderPrograms = (() => {
  const sources = new WeakMap()
  const deferred = new WeakSet()
  const pairs = new WeakMap()
  const ready = new Map()
  const knownSources = new Set()
  let catalogue, context

  async function load(url) {
    if (!url) return
    const controller = new AbortController()
    const timer = setTimeout(() => controller.abort(), 8000)
    try {
      const file = await fetch(url, {signal:controller.signal})
      if (!file.ok) return
      const data = await new Response(file.body.pipeThrough(new DecompressionStream("gzip"))).json()
      if (data.length === 2 && data[0].length < 16000 && data[1].length <= 350) catalogue = data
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
    const shaders = new Map()
    let program
    try {
      for (const entry of entries) {
        const texts = entry.map(row => row.map(n => lines[n]).join("\n"))
        program = gl.createProgram()
        if (!program) break
        for (const [i, text] of texts.entries()) {
          let shader = shaders.get(text)
          if (!shader) {
            shader = gl.createShader(i === 0 ? gl.VERTEX_SHADER : gl.FRAGMENT_SHADER)
            if (!shader) throw Error("Shader allocation failed")
            gl.shaderSource(shader, text)
            gl.compileShader(shader)
            shaders.set(text, shader)
          }
          knownSources.add(text)
          gl.attachShader(program, shader)
        }
        gl.linkProgram(program)
        const key = texts.join("\0")
        if (!ready.has(key)) ready.set(key, [])
        ready.get(key).push(program)
        program = null
      }
    } catch {
      if (program) gl.deleteProgram(program)
    } finally {
      for (const shader of shaders.values()) gl.deleteShader(shader)
    }
    gl.canvas.addEventListener("webglcontextlost", () => {
      ready.clear()
      knownSources.clear()
      context = null
    }, {once:true})
  }

  function source(shader, text) {
    if (catalogue || ready.size) sources.set(shader, text)
  }

  function compile(gl, shader) {
    if (gl === context && knownSources.has(sources.get(shader))) {
      deferred.add(shader)
      return
    }
    gl.compileShader(shader)
  }

  function shaderParam(gl, shader, pname) {
    if (pname === gl.COMPILE_STATUS && deferred.has(shader)) return 1
    return gl.getShaderParameter(shader, pname)
  }

  function attach(program, shader) {
    if (!ready.size) return
    if (!pairs.has(program)) pairs.set(program, [])
    pairs.get(program).push({shader, text: sources.get(shader)})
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
    if (gl === context && pair?.length === 2 && pair[0].text && pair[1].text) {
      if (pair[1].text.includes("gl_Position")) pair.reverse()
      const key = pair[0].text + "\0" + pair[1].text
      const items = ready.get(key)
      if (items?.length) {
        const compiled = items.pop()
        if (!items.length) ready.delete(key)
        if (!ready.size) knownSources.clear()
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
  return {load,submit,source,compile,shaderParam,attach,link,skip}
})()
