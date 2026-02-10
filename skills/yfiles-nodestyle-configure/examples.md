# Configurable Custom Node Styles - Examples

## Example 1: Constructor-Based Configuration

```typescript
import { NodeStyleBase, SvgVisual, type IRenderContext, type INode } from '@yfiles/yfiles'

export class ConfigurableNodeStyle extends NodeStyleBase {
  constructor(public fillColor: string = '#0b7189') {
    super()
  }

  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    const { x, y, width, height } = node.layout

    rect.setAttribute('x', String(x))
    rect.setAttribute('y', String(y))
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', this.fillColor)
    rect.setAttribute('stroke', '#333')

    return new SvgVisual(rect)
  }
}
```

**Usage:**
```typescript
// Create different styles with different colors
const blueStyle = new ConfigurableNodeStyle('#0b7189')
const redStyle = new ConfigurableNodeStyle('#b91c3b')

graph.createNode({ style: blueStyle })
graph.createNode({ style: redStyle })
```

## Example 2: Data Binding from node.tag

```typescript
import { type TaggedSvgVisual } from '@yfiles/yfiles'

type Cache = { width: number; height: number; fillColor: string }
type CustomVisual = TaggedSvgVisual<SVGPathElement, Cache>

export class DataBoundNodeStyle extends NodeStyleBase<CustomVisual> {
  protected createVisual(context: IRenderContext, node: INode): CustomVisual {
    const { x, y, width, height } = node.layout

    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
    path.setAttribute('d', this.createPathData(0, 0, width, height))

    // Get color from node.tag, fallback to default
    const fillColor = node.tag?.color ?? '#0b7189'
    path.setAttribute('fill', fillColor)
    path.setAttribute('stroke', '#333')

    SvgVisual.setTranslate(path, x, y)

    return SvgVisual.from(path, { width, height, fillColor })
  }

  protected updateVisual(
    context: IRenderContext,
    oldVisual: CustomVisual,
    node: INode
  ): CustomVisual {
    const { x, y, width, height } = node.layout
    const path = oldVisual.svgElement
    const cache = oldVisual.tag

    const fillColor = node.tag?.color ?? '#0b7189'

    if (fillColor !== cache.fillColor) {
      path.setAttribute('fill', fillColor)
      cache.fillColor = fillColor
    }

    if (width !== cache.width || height !== cache.height) {
      path.setAttribute('d', this.createPathData(0, 0, width, height))
      cache.width = width
      cache.height = height
    }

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

**Usage:**
```typescript
graph.createNode({ tag: { color: '#b91c3b' } })
graph.createNode({ tag: { color: '#9e7cb5' } })
graph.createNode({ tag: { color: '#0b7189' } })
```

## Example 3: Combined Configuration (Constructor + tag)

```typescript
export class CombinedConfigStyle extends NodeStyleBase {
  constructor(
    public defaultFill: string = '#0b7189',
    public defaultStroke: string = '#333'
  ) {
    super()
  }

  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    const { x, y, width, height } = node.layout

    // tag overrides constructor defaults
    const fillColor = node.tag?.color ?? this.defaultFill
    const strokeColor = node.tag?.stroke ?? this.defaultStroke

    rect.setAttribute('x', String(x))
    rect.setAttribute('y', String(y))
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', fillColor)
    rect.setAttribute('stroke', strokeColor)

    return new SvgVisual(rect)
  }
}
```

**Usage:**
```typescript
const style = new CombinedConfigStyle('#0b7189', '#042d37')

// Uses defaults
graph.createNode({ style })

// Overrides fill from tag
graph.createNode({ style, tag: { color: '#ff0000' } })

// Overrides both
graph.createNode({ style, tag: { color: '#ff0000', stroke: '#aa0000' } })
```

## Example 4: Text Rendering with TextRenderSupport

```typescript
import {
  NodeStyleBase,
  SvgVisual,
  TextRenderSupport,
  Font,
  TextWrapping,
  Size,
  type IRenderContext,
  type INode
} from '@yfiles/yfiles'

export class TextNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout

    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Background
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', node.tag?.color ?? '#0b7189')
    rect.setAttribute('stroke', '#333')
    g.appendChild(rect)

    // Text
    const title = node.tag?.title
    if (title) {
      const text = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      text.setAttribute('fill', '#eee')
      SvgVisual.setTranslate(text, 10, 5)

      TextRenderSupport.addText({
        targetElement: text,
        text: title,
        font: new Font('sans-serif', 12),
        wrapping: TextWrapping.WRAP_CHARACTER_ELLIPSIS,
        maximumSize: new Size(width - 20, height - 10)
      })

      g.appendChild(text)
    }

    return new SvgVisual(g)
  }
}
```

**Usage:**
```typescript
graph.createNode({
  tag: {
    color: '#0b7189',
    title: 'Node Title'
  }
})
```

## Example 5: Conditional Rendering (Badge/Icon)

```typescript
import { type TaggedSvgVisual } from '@yfiles/yfiles'

type Cache = {
  width: number
  height: number
  fillColor: string
  showBadge: boolean
}
type CustomVisual = TaggedSvgVisual<SVGGElement, Cache>

export class BadgeNodeStyle extends NodeStyleBase<CustomVisual> {
  protected createVisual(context: IRenderContext, node: INode): CustomVisual {
    const { x, y, width, height } = node.layout

    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Main shape
    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
    const fillColor = node.tag?.color ?? '#0b7189'
    path.setAttribute('d', this.createPathData(0, 0, width, height))
    path.setAttribute('fill', fillColor)
    path.setAttribute('stroke', '#333')
    g.appendChild(path)

    // Conditional badge
    const showBadge = node.tag?.showBadge ?? false
    if (showBadge) {
      const badge = document.createElementNS('http://www.w3.org/2000/svg', 'circle')
      badge.setAttribute('cx', String(width - 10))
      badge.setAttribute('cy', '10')
      badge.setAttribute('r', '8')
      badge.setAttribute('fill', '#6c9f44')
      badge.setAttribute('stroke', '#496c2e')
      g.appendChild(badge)
    }

    return SvgVisual.from(g, { width, height, fillColor, showBadge })
  }

  protected updateVisual(
    context: IRenderContext,
    oldVisual: CustomVisual,
    node: INode
  ): CustomVisual {
    const { x, y, width, height } = node.layout
    const g = oldVisual.svgElement
    const cache = oldVisual.tag

    const showBadge = node.tag?.showBadge ?? false

    // If badge visibility changed, recreate
    if (showBadge !== cache.showBadge) {
      return this.createVisual(context, node)
    }

    const fillColor = node.tag?.color ?? '#0b7189'
    const path = g.firstElementChild as SVGPathElement

    if (fillColor !== cache.fillColor) {
      path.setAttribute('fill', fillColor)
      cache.fillColor = fillColor
    }

    if (width !== cache.width || height !== cache.height) {
      path.setAttribute('d', this.createPathData(0, 0, width, height))
      cache.width = width
      cache.height = height
    }

    SvgVisual.setTranslate(g, x, y)
    return oldVisual
  }

  private createPathData(x: number, y: number, width: number, height: number): string {
    const tabWidth = 50
    const tabHeight = 14
    return `M ${x} ${y} h ${tabWidth} v ${tabHeight} h ${width - tabWidth} v ${height - tabHeight} h ${-width} z`
  }
}
```

**Usage:**
```typescript
graph.createNode({ tag: { showBadge: true } })
graph.createNode({ tag: { showBadge: false } })
```

## Example 6: Multi-Property Configuration

```typescript
type NodeData = {
  color?: string
  stroke?: string
  title?: string
  subtitle?: string
  icon?: string
  status?: 'active' | 'inactive' | 'error'
}

export class RichNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const data: NodeData = node.tag ?? {}

    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Background color based on status
    const fillColor = data.color ?? this.getStatusColor(data.status)
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', fillColor)
    rect.setAttribute('stroke', data.stroke ?? '#333')
    g.appendChild(rect)

    // Title
    if (data.title) {
      const titleText = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      titleText.setAttribute('fill', '#fff')
      SvgVisual.setTranslate(titleText, 10, 20)
      TextRenderSupport.addText({
        targetElement: titleText,
        text: data.title,
        font: new Font('sans-serif', 14, FontWeight.BOLD),
        maximumSize: new Size(width - 20, 20)
      })
      g.appendChild(titleText)
    }

    // Subtitle
    if (data.subtitle) {
      const subtitleText = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      subtitleText.setAttribute('fill', '#ddd')
      SvgVisual.setTranslate(subtitleText, 10, 40)
      TextRenderSupport.addText({
        targetElement: subtitleText,
        text: data.subtitle,
        font: new Font('sans-serif', 10),
        maximumSize: new Size(width - 20, 15)
      })
      g.appendChild(subtitleText)
    }

    return new SvgVisual(g)
  }

  private getStatusColor(status?: string): string {
    switch (status) {
      case 'active': return '#6c9f44'
      case 'error': return '#b91c3b'
      case 'inactive': return '#888'
      default: return '#0b7189'
    }
  }
}
```

**Usage:**
```typescript
graph.createNode({
  tag: {
    title: 'Server',
    subtitle: 'prod-01',
    status: 'active'
  }
})
```

## Common Patterns

### Optional Chaining for Safe Access
```typescript
const color = node.tag?.color ?? '#0b7189'
const title = node.tag?.title ?? ''
```

### Type-Safe Tag
```typescript
type NodeData = {
  color?: string
  title?: string
}

protected createVisual(context: IRenderContext, node: INode): SvgVisual {
  const data = node.tag as NodeData | undefined
  const color = data?.color ?? '#0b7189'
}
```

### Cache Structural Changes
```typescript
type Cache = {
  // ... other cache data
  showBadge: boolean
  hasTitle: boolean
}

// In updateVisual: recreate if structure changed
if (showBadge !== cache.showBadge || hasTitle !== cache.hasTitle) {
  return this.createVisual(context, node)
}
```
