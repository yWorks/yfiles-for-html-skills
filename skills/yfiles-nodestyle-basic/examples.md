# Basic Custom Node Styles - Examples

## Example 1: Simple Rectangle Style

```typescript
import {
  NodeStyleBase,
  SvgVisual,
  type IRenderContext,
  type INode,
  type Visual
} from '@yfiles/yfiles'

export class RectangleNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): Visual | null {
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    const { x, y, width, height } = node.layout

    rect.setAttribute('x', String(x))
    rect.setAttribute('y', String(y))
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', '#0b7189')
    rect.setAttribute('stroke', '#042d37')

    return new SvgVisual(rect)
  }
}
```

**Usage:**
```typescript
graph.nodeDefaults.style = new RectangleNodeStyle()
graph.createNode()
```

## Example 2: Using baseVal (Alternative)

```typescript
export class RectangleNodeStyle2 extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): Visual | null {
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    const { x, y, width, height } = node.layout

    // Alternative: use baseVal instead of setAttribute
    rect.x.baseVal.value = x
    rect.y.baseVal.value = y
    rect.width.baseVal.value = width
    rect.height.baseVal.value = height

    // Colors still need setAttribute
    rect.setAttribute('fill', '#0b7189')
    rect.setAttribute('stroke', '#042d37')

    return new SvgVisual(rect)
  }
}
```

## Example 3: Custom Shape with SVG Path

```typescript
export class CustomShapeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): Visual | null {
    const { x, y, width, height } = node.layout

    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')

    // Create custom shape (tab shape)
    const tabWidth = 50
    const tabHeight = 14
    const pathData = `M ${x} ${y} h ${tabWidth} v ${tabHeight} h ${width - tabWidth} v ${height - tabHeight} h ${-width} z`

    path.setAttribute('d', pathData)
    path.setAttribute('fill', '#0b7189')
    path.setAttribute('stroke', '#042d37')

    return new SvgVisual(path)
  }
}
```

## Example 4: With Translation (Recommended Pattern)

```typescript
export class TranslatedShapeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): Visual | null {
    const { x, y, width, height } = node.layout

    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')

    // Render at origin (0,0), then translate
    const pathData = this.createPathData(0, 0, width, height)
    path.setAttribute('d', pathData)
    path.setAttribute('fill', '#0b7189')
    path.setAttribute('stroke', '#042d37')

    // Translate to actual position
    SvgVisual.setTranslate(path, x, y)

    return new SvgVisual(path)
  }

  private createPathData(x: number, y: number, width: number, height: number): string {
    const tabWidth = 50
    const tabHeight = 14
    return `M ${x} ${y} h ${tabWidth} v ${tabHeight} h ${width - tabWidth} v ${height - tabHeight} h ${-width} z`
  }
}
```

## Example 5: With updateVisual (Performance Optimization)

```typescript
import { type TaggedSvgVisual } from '@yfiles/yfiles'

type Cache = { width: number; height: number }
type CustomVisual = TaggedSvgVisual<SVGPathElement, Cache>

export class OptimizedNodeStyle extends NodeStyleBase<CustomVisual> {
  protected createVisual(context: IRenderContext, node: INode): CustomVisual {
    const { x, y, width, height } = node.layout

    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
    path.setAttribute('d', this.createPathData(0, 0, width, height))
    path.setAttribute('fill', '#0b7189')
    path.setAttribute('stroke', '#042d37')

    SvgVisual.setTranslate(path, x, y)

    // Cache size information
    return SvgVisual.from(path, { width, height })
  }

  protected updateVisual(
    context: IRenderContext,
    oldVisual: CustomVisual,
    node: INode
  ): CustomVisual {
    const { x, y, width, height } = node.layout
    const path = oldVisual.svgElement
    const cache = oldVisual.tag

    // Only update path if size changed
    if (width !== cache.width || height !== cache.height) {
      path.setAttribute('d', this.createPathData(0, 0, width, height))
      oldVisual.tag = { width, height }
    }

    // Always update position
    SvgVisual.setTranslate(path, x, y)

    return oldVisual
  }

  private createPathData(x: number, y: number, width: number, height: number): string {
    const tabWidth = 50
    const tabHeight = 14
    return `M ${x} ${y} h ${tabWidth} v ${tabHeight} h ${width - tabWidth} v ${height - tabHeight} h ${-width} z`
  }
}
```

## Example 6: Group Container with Multiple Elements

```typescript
type Cache = { width: number; height: number }
type CustomVisual = TaggedSvgVisual<SVGGElement, Cache>

export class GroupNodeStyle extends NodeStyleBase<CustomVisual> {
  protected createVisual(context: IRenderContext, node: INode): CustomVisual {
    const { x, y, width, height } = node.layout

    // Create group container
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Add background
    const background = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    background.setAttribute('width', String(width))
    background.setAttribute('height', String(height))
    background.setAttribute('fill', '#0b7189')
    background.setAttribute('stroke', '#042d37')
    g.appendChild(background)

    // Add icon or badge
    const circle = document.createElementNS('http://www.w3.org/2000/svg', 'circle')
    circle.setAttribute('cx', String(width - 10))
    circle.setAttribute('cy', '10')
    circle.setAttribute('r', '5')
    circle.setAttribute('fill', '#ff0000')
    g.appendChild(circle)

    return SvgVisual.from(g, { width, height })
  }

  protected updateVisual(
    context: IRenderContext,
    oldVisual: CustomVisual,
    node: INode
  ): CustomVisual {
    const { x, y, width, height } = node.layout
    const g = oldVisual.svgElement
    const cache = oldVisual.tag

    if (width !== cache.width || height !== cache.height) {
      // Recreate if size changed (simpler for this example)
      return this.createVisual(context, node)
    }

    SvgVisual.setTranslate(g, x, y)
    return oldVisual
  }
}
```

## Example 7: Using SVG with Framework (React/Vue Concept)

```typescript
export class FrameworkNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): Visual | null {
    const { x, y, width, height } = node.layout

    // You can create SVG using any framework/library
    // For example, using template literals:
    const svgString = `
      <g transform="translate(${x}, ${y})">
        <rect width="${width}" height="${height}" fill="#0b7189" stroke="#042d37"/>
        <circle cx="${width - 10}" cy="10" r="5" fill="#ff0000"/>
      </g>
    `

    // Parse string to DOM
    const parser = new DOMParser()
    const doc = parser.parseFromString(svgString, 'image/svg+xml')
    const element = doc.documentElement

    return new SvgVisual(element as SVGElement)
  }
}
```

## Common Patterns

### Creating SVG Elements
```typescript
const element = document.createElementNS('http://www.w3.org/2000/svg', 'tagName')
```

### Setting Attributes
```typescript
// Option 1: setAttribute
element.setAttribute('fill', '#0b7189')
element.setAttribute('width', String(100))

// Option 2: baseVal (for specific properties)
rectElement.width.baseVal.value = 100
```

### Positioning
```typescript
// Option 1: Direct attributes
element.setAttribute('x', String(x))
element.setAttribute('y', String(y))

// Option 2: Translation (recommended)
SvgVisual.setTranslate(element, x, y)
```

### Visual Caching
```typescript
// Create with cache
return SvgVisual.from(element, { width, height, color: '#0b7189' })

// Read cache in updateVisual
const cache = oldVisual.tag
if (cache.width !== newWidth) {
  // Update needed
}
```
