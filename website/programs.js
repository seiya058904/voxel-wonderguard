// Godot 4.7.2 links programs synchronously on first use. Submit the same
// GLSL in parallel on its real context, then hand over each exact match once.
// A different renderer configuration simply keeps Godot's usual link path.
const wonderPrograms = (() => {
  const sources = new WeakMap()
  const pairs = new WeakMap()
  const ready = new Map()
  let catalogue, context

  async function load(url) {
    if (!url) return
    const controller = new AbortController()
    const timer = setTimeout(() => controller.abort(), 8000)
    try {
      const file = await fetch(url, {signal:controller.signal})
      if (!file.ok) return
      const data = await new Response(file.body.pipeThrough(new DecompressionStream("gzip"))).json()
      const [lines, entries] = data
      if (lines.length < 16000 && entries.length <= 350) catalogue = data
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
    const shaders = new Map()
    context = gl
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
    gl.canvas.addEventListener("webglcontextlost", () => ready.clear(), {once:true})
  }

  function source(shader, text) {
    if (catalogue || ready.size) sources.set(shader, text)
  }

  function attach(program, shader) {
    if (!ready.size) return
    if (!pairs.has(program)) pairs.set(program, [])
    pairs.get(program).push(sources.get(shader))
  }

  function link(gl, program, handles) {
    const pair = pairs.get(program)
    pairs.delete(program)
    if (gl === context && pair?.length === 2 && pair.every(Boolean)) {
      if (pair[1].includes("gl_Position")) pair.reverse()
      const key = pair.join("\0")
      const items = ready.get(key)
      if (items?.length) {
        const compiled = items.pop()
        if (!items.length) ready.delete(key)
        // Preserve Emscripten's handle and uniform bookkeeping. Godot still
        // checks the actual link result and binds all of its own uniforms.
        Object.assign(compiled, program)
        handles[program.name] = compiled
        gl.deleteProgram(program)
        return compiled
      }
    }
    gl.linkProgram(program)
    return program
  }
  return {load,submit,source,attach,link,skip:program => pairs.delete(program)}
})()
