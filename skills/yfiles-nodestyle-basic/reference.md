# Basic Custom Node Styles - Reference

## NodeStyleBase Class

Abstract base class for custom node styles. Only `createVisual()` is required, but `updateVisual()` is highly recommended.

### Required Method

**`createVisual(context: IRenderContext, node: INode): Visual | null`**
- Called when node needs to be rendered
- Returns SVG wrapped in SvgVisual
- Should create complete visual representation

### Recommended Method

**`updateVisual(context: IRenderContext, oldVisual: Visual, node: INode): Visual | null`**
- Called when node needs to be rerendered
- Receives previous visual
- Should update existing visual instead of recreating
- Return recreated visual if update not possible

### Type Parameter

```typescript
export class CustomNodeStyle extends NodeStyleBase<CustomVisual> {
  // CustomVisual = TaggedSvgVisual<SVGElement, CacheType>
}
```

Specifying type parameter helps TypeScript with updateVisual implementation.

## SvgVisual Class

Wrapper for SVG elements in yFiles rendering system.

### Creating SvgVisual

```typescript
// Basic
const visual = new SvgVisual(svgElement)

// With cache data (recommended)
const visual = SvgVisual.from(svgElement, cacheData)
```

### Accessing SVG Element

```typescript
const element = visual.svgElement
```

### Accessing Cache

```typescript
const cache = visual.tag
```

### Translation Helper

```typescript
SvgVisual.setTranslate(element, x, y)
```

Equivalent to:
```typescript
element.setAttribute('transform', `translate(${x} ${y})`)
```

## Visual Caching Pattern

### Why Cache?

updateVisual() is called frequently (pan, zoom, edit). Caching avoids:
- Expensive path calculations
- Unnecessary DOM updates
- Color/style recalculations

### Cache Type

```typescript
type Cache = {
  width: number
  height: number
  color?: string
  // Any data needed to determine if update is required
}

type CustomVisual = TaggedSvgVisual<SVGPathElement, Cache>
```

### createVisual with Cache

```typescript
protected createVisual(context: IRenderContext, node: INode): CustomVisual {
  const { width, height } = node.layout
  const color = node.tag?.color ?? '#0b7189'

  // Create SVG
  const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
  path.setAttribute('d', this.createPath(width, height))
  path.setAttribute('fill', color)

  // Return with cache
  return SvgVisual.from(path, { width, height, color })
}
```

### updateVisual with Cache

```typescript
protected updateVisual(
  context: IRenderContext,
  oldVisual: CustomVisual,
  node: INode
): CustomVisual {
  const { width, height } = node.layout
  const color = node.tag?.color ?? '#0b7189'

  const path = oldVisual.svgElement
  const cache = oldVisual.tag

  // Check what changed
  if (width !== cache.width || height !== cache.height) {
    path.setAttribute('d', this.createPath(width, height))
    cache.width = width
    cache.height = height
  }

  if (color !== cache.color) {
    path.setAttribute('fill', color)
    cache.color = color
  }

  return oldVisual
}
```

### When to Recreate

If structure changes (e.g., adding/removing elements), recreate:

```typescript
protected updateVisual(
  context: IRenderContext,
  oldVisual: CustomVisual,
  node: INode
): CustomVisual {
  const showBadge = node.tag?.showBadge
  const cache = oldVisual.tag

  if (showBadge !== cache.showBadge) {
    // Structure changed - recreate
    return this.createVisual(context, node)
  }

  // Otherwise update
  // ...
}
```

## SVG Creation Patterns

### Basic Shapes

```typescript
// Rectangle
const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
rect.setAttribute('x', '0')
rect.setAttribute('y', '0')
rect.setAttribute('width', '100')
rect.setAttribute('height', '50')

// Circle
const circle = document.createElementNS('http://www.w3.org/2000/svg', 'circle')
circle.setAttribute('cx', '50')
circle.setAttribute('cy', '25')
circle.setAttribute('r', '20')

// Ellipse
const ellipse = document.createElementNS('http://www.w3.org/2000/svg', 'ellipse')
ellipse.setAttribute('cx', '50')
ellipse.setAttribute('cy', '25')
ellipse.setAttribute('rx', '40')
ellipse.setAttribute('ry', '20')

// Line
const line = document.createElementNS('http://www.w3.org/2000/svg', 'line')
line.setAttribute('x1', '0')
line.setAttribute('y1', '0')
line.setAttribute('x2', '100')
line.setAttribute('y2', '50')
```

### Path Element

```typescript
const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')

// Commands:
// M = moveto (x y)
// L = lineto (x y)
// H = horizontal lineto (x)
// V = vertical lineto (y)
// C = curveto (x1 y1, x2 y2, x y)
// Z = closepath

const pathData = 'M 0 0 L 100 0 L 100 50 L 0 50 Z'
path.setAttribute('d', pathData)
```

### Groups

```typescript
const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
g.appendChild(rect)
g.appendChild(circle)
g.appendChild(text)
```

### Common Attributes

```typescript
// Colors
element.setAttribute('fill', '#0b7189')
element.setAttribute('stroke', '#042d37')
element.setAttribute('stroke-width', '2')

// Opacity
element.setAttribute('opacity', '0.5')
element.setAttribute('fill-opacity', '0.8')

// Transform
element.setAttribute('transform', 'translate(10, 20)')
element.setAttribute('transform', 'rotate(45)')
element.setAttribute('transform', 'scale(2)')
```

## Performance Tips

1. **Always implement updateVisual()** - Massive performance improvement
2. **Cache expensive calculations** - Path data, colors, computed values
3. **Render at origin, then translate** - Simplifies path calculations
4. **Use baseVal for numeric values** - Slightly faster than setAttribute
5. **Minimize DOM manipulations** - Check cache before updating
6. **Avoid recreating in updateVisual()** - Only when structure changes

## Common Pitfalls

### Don't forget SVG namespace
```typescript
// Wrong
document.createElement('rect')

// Right
document.createElementNS('http://www.w3.org/2000/svg', 'rect')
```

### Convert numbers to strings for setAttribute
```typescript
// Wrong
rect.setAttribute('width', 100)

// Right
rect.setAttribute('width', String(100))
// or
rect.setAttribute('width', '100')
```

### Return visual from methods
```typescript
// Wrong
protected createVisual(context: IRenderContext, node: INode): Visual {
  const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
  // ...
  // Forgot to return!
}

// Right
protected createVisual(context: IRenderContext, node: INode): Visual {
  const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
  // ...
  return new SvgVisual(rect)
}
```

### Update cache after modifications
```typescript
// Wrong
if (width !== cache.width) {
  path.setAttribute('d', newPath)
  // Forgot to update cache!
}

// Right
if (width !== cache.width) {
  path.setAttribute('d', newPath)
  cache.width = width
}
```

## Node Layout Access

```typescript
protected createVisual(context: IRenderContext, node: INode): Visual {
  const layout = node.layout

  // Properties
  layout.x        // top-left x
  layout.y        // top-left y
  layout.width    // width
  layout.height   // height
  layout.center   // center point
  layout.topLeft  // top-left point
  layout.topRight // etc...

  // Destructure common pattern
  const { x, y, width, height } = node.layout
}
```

## IRenderContext

The context parameter provides:
- `canvasComponent` - The GraphComponent
- `zoom` - Current zoom level
- `viewportRect` - Visible area
- Useful for responsive rendering decisions
