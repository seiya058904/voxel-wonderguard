// Replay the exported Godot processor, including slow main-thread replies.
// Test the PCM protocol without a physical audio device.
const assert = require("node:assert/strict")
const fs = require("node:fs")
const code = fs.readFileSync(process.argv[2] || "build/site/index.audio.worklet.js", "utf8")
let Processor
class Base {
  constructor() { this.port = {} }
}
new Function("AudioWorkletProcessor", "registerProcessor", code)(Base, (name, impl) => {
  assert.equal(name, "godot-processor")
  Processor = impl
})

function replay(channels, depth, stall) {
  const node = new Processor()
  const quantum = channels * 128
  const capacity = depth * quantum
  let produced = 0, consumed = 0, request = 0, messages = 0, gaps = 0
  const samples = count => Float32Array.from({length:count}, () => ++produced)
  const receive = (cmd, data) => node.port.onmessage({data:{cmd, data}})
  node.port.postMessage = ({cmd, data}) => {
    assert.equal(cmd, "read")
    assert.equal(request, 0)
    assert.ok(data > 0 && data <= capacity && data % quantum === 0)
    request = data
    messages++
  }
  receive("start_nothreads", [samples(capacity), 0])
  const out = Array.from({length:channels}, () => new Float32Array(128))
  for (let tick = 0; tick < 400; tick++) {
    if (request && (!stall || tick % 80 >= 45)) {
      const n = request
      request = 0
      receive("chunk", samples(n))
    }
    for (const channel of out) channel.fill(0)
    const available = produced - consumed
    assert.ok(available >= 0 && available <= capacity)
    assert.ok(node.process([], [out], {}))
    if (!available) gaps++
    for (let i = 0; i < 128; i++) {
      for (const channel of out) assert.equal(channel[i], available ? ++consumed : 0)
    }
  }
  assert.ok(consumed > capacity * 2)
  if (stall) assert.ok(gaps > 0 && out[0][0] > 0)
  else {
    assert.equal(gaps, 0)
    if (depth >= 16) assert.equal(messages, 100)
  }
  receive("stop", null)
  assert.equal(node.process([], [out], {}), false)
}

for (const channels of [1, 2, 6]) {
  for (const depth of [1, 2, 4, 8, 16, 32]) {
    replay(channels, depth, false)
    replay(channels, depth, true)
  }
}
console.log("PCM refill, wrap, stall recovery and stop passed for 36 cases")
