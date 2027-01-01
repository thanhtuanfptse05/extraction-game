// Clip each pavement once, then split it into vertical strips. This preserves
// holes in loops and avoids coplanar triangles where two roads meet.
function pavement(parts) {
  return clip(paths(parts.map(part => part.ring)))
}

function strips(parts) {
  const edges = []
  const cuts = new Set()
  for (const ring of pavement(parts)) {
    ring.forEach((a, i) => {
      const b = ring[(i + 1) % ring.length]
      cuts.add(a.X)
      if (a.X !== b.X) edges.push(a.X < b.X ? [a, b] : [b, a])
    })
  }
  const xs = Array.from(cuts).sort((a, b) => a - b)
  const result = []
  for (let i = 1; i < xs.length; i++) {
    const left = xs[i - 1], right = xs[i]
    const spans = []
    for (const [a, b] of edges) {
      if (a.X > left || b.X < right) continue
      const at = x => (a.Y + (x - a.X) * (b.Y - a.Y) / (b.X - a.X)) / unit
      spans.push([at(left), at(right)])
    }
    spans.sort((a, b) => a[0] + a[1] - b[0] - b[1])
    if (spans.length % 2) throw Error('Biên mặt đường chưa khép kín')
    for (let j = 0; j < spans.length; j += 2) {
      const top = spans[j], bottom = spans[j + 1]
      const ring = [[left / unit, top[0]], [right / unit, top[1]]]
      if (Math.fround(bottom[1]) > Math.fround(top[1])) ring.push([right / unit, bottom[1]])
      if (Math.fround(bottom[0]) > Math.fround(top[0])) ring.push([left / unit, bottom[0]])
      if (ring.length >= 3) result.push({ring})
    }
  }
  return result
}

function drawPavement(g, parts, pt) {
  for (const [type, color] of Object.entries(roadColors)) {
    const rings = pavement(parts.filter(part => part.r.type === type && !part.pad?.hidden))
    pathOf(g, rings, q => pt([q.X / unit, q.Y / unit]))
    g.fillStyle = color + '77'
    g.fill('evenodd')
  }
}
