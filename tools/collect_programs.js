// Build-only recorder. Runs inside an isolated browser served on loopback.
(async () => {
  const api = WebGL2RenderingContext.prototype
  // This build pass needs program sources only. Skip rasterization on the
  // software GPU. Full visual and input tests run on the unmodified export.
  for (const draw of ["drawArrays","drawElements","drawRangeElements","drawArraysInstanced","drawElementsInstanced"]) {
    api[draw] = () => {}
  }
  const source = new WeakMap()
  const shaders = new WeakMap()
  const lines = new Map()
  const pairs = []
  function tap(name, callback) {
    const original = api[name]
    api[name] = function (...args) {
      callback(...args)
      return original.apply(this, args)
    }
  }
  tap("shaderSource", (s, text) => source.set(s, text))
  tap("attachShader", (p, s) => {
    if (!shaders.has(p)) shaders.set(p, [])
    shaders.get(p).push(source.get(s))
  })
  tap("linkProgram", p => {
    const pair = shaders.get(p)
    if (pair?.length !== 2 || !pair[0]?.startsWith("#version 300 es")) return
    if (pair[1].includes("gl_Position")) pair.reverse()
    if (!pair[0].includes("gl_Position")) return
    pairs.push(pair.map(text => text.split("\n").map(line => {
      if (!lines.has(line)) lines.set(line, lines.size)
      return lines.get(line)
    })))
  })
  async function frames(n) {
    for (let i=0;i<n;i++) await new Promise(resolve => requestAnimationFrame(resolve))
  }
  while (!window.wonderReady) await frames(1)
  const canvas = document.querySelector("canvas")
  canvas.focus()
  const press = async (code, keyCode) => {
    for (const type of ["keydown", "keyup"]) {
      canvas.dispatchEvent(new KeyboardEvent(type, {key:code,code,keyCode,which:keyCode,bubbles:true}))
      await frames(2)
    }
  }
  // Capture the opening volley and its impact, including on software GPUs.
  const start = performance.now()
  await frames(26)
  while (performance.now() - start < 3000) await frames(1)
  const opening = pairs.length
  const bounds = canvas.getBoundingClientRect()
  const scale = Math.min(bounds.width/1600, bounds.height/900)
  async function click(x,y) {
    for (const type of ["mousemove","mousedown","mouseup"]) {
      canvas.dispatchEvent(new MouseEvent(type, {
        clientX:bounds.left+bounds.width/2 + (x-800)*scale, clientY:bounds.top+bounds.height/2 + (y-450)*scale,
        button:0,buttons:type==="mousedown"?1:0,bubbles:true
      }))
      await frames(2)
    }
  }
  // Mirror the animated guide visit in browser_check.py.
  await click(360,536)
  await click(690,710)
  await click(1434,623)
  await click(673,90)
  await click(934,90)
  await click(832,700)
  await press("Enter",13)
  const demoStart = performance.now()
  await frames(36)
  while (performance.now() - demoStart < 4200) await frames(1)
  await press("Escape",27)
  await press("Escape",27)
  await press("Enter",13)
  const counts = [pairs.length]
  const visited = [window.wonderIsland]
  for (let i=1;i<=11;i++){
    await press("ArrowRight",39)
    await frames(3)
    visited.push(window.wonderIsland)
    counts.push(pairs.length)
  }
  // First battle, placement preview, upgrade, combat and the first spell.
  await press("Enter",13)
  await frames(6)
  await press("Digit1",49)
  await click(508,517)
  await click(508,517)
  await press("KeyU",85)
  await press("Escape",27)
  await press("Space",32)
  const waveStart = performance.now()
  await frames(20)
  while (performance.now() - waveStart < 1400) await frames(1)
  await press("KeyF",70)
  await click(850,370)
  const castStart = performance.now()
  await frames(24)
  while (performance.now() - castStart < 1200) await frames(1)
  await fetch("/@@TOKEN@@", {method:"POST",body:JSON.stringify([opening,counts,visited,Array.from(lines.keys()),pairs])})
})()
