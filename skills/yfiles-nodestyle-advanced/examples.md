# Advanced Node Style Features - Examples

## Example 1: Basic isVisible Implementation

```typescript
import { NodeStyleBase, type ICanvasContext, type Rect, type INode } from '@yfiles/yfiles'

export class OptimizedNodeStyle extends NodeStyleBase {
  protected isVisible(
    context: ICanvasContext,
    rectangle: Rect,
    node: INode
  ): boolean {
    // Check if node layout intersects viewport
    return node.layout.toRect().intersects(rectangle)
  }
}
```

## Example 2: isVisible with Custom Bounds

```typescript
export class BadgeNodeStyle extends NodeStyleBase {
  protected isVisible(
    context: ICanvasContext,
    rectangle: Rect,
    node: INode
  ): boolean {
    // Include badge in visibility check
    const bounds = this.getBounds(context, node)
    return bounds.intersects(rectangle)
  }

  protected getBounds(context: ICanvasContext, node: INode): Rect {
    // Node extends 10px beyond layout for badge
    return node.layout.toRect().getEnlarged(10)
  }
}
```

## Example 3: getBounds with Badge

```typescript
export class NodeWithBadgeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')

    // Main shape
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', '#0b7189')
    g.appendChild(rect)

    // Badge extending beyond bounds
    if (node.tag?.showBadge) {
      const badge = document.createElementNS('http://www.w3.org/2000/svg', 'circle')
      badge.setAttribute('cx', String(width))  // At right edge
      badge.setAttribute('cy', '0')            // At top
      badge.setAttribute('r', '8')
      badge.setAttribute('fill', '#ff0000')
      g.appendChild(badge)
    }

    SvgVisual.setTranslate(g, x, y)
    return new SvgVisual(g)
  }

  protected getBounds(context: ICanvasContext, node: INode): Rect {
    const layout = node.layout.toRect()

    if (node.tag?.showBadge) {
      // Badge extends 8px beyond right-top corner
      return layout.getEnlarged(8)
    }

    return layout
  }

  protected isVisible(
    context: ICanvasContext,
    rectangle: Rect,
    node: INode
  ): boolean {
    return this.getBounds(context, node).intersects(rectangle)
  }
}
```

## Example 4: Group Node Style

```typescript
export class CustomGroupNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Group background
    const background = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    background.setAttribute('width', String(width))
    background.setAttribute('height', String(height))
    background.setAttribute('fill', '#e0e0e0')
    background.setAttribute('stroke', '#999')
    background.setAttribute('rx', '5')  // Rounded corners
    g.appendChild(background)

    // Tab for title
    const tabWidth = Math.min(100, width)
    const tabHeight = 20
    const tab = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    tab.setAttribute('width', String(tabWidth))
    tab.setAttribute('height', String(tabHeight))
    tab.setAttribute('fill', '#0b7189')
    tab.setAttribute('stroke', '#042d37')
    g.appendChild(tab)

    // Title text
    const title = node.tag?.title ?? 'Group'
    const text = document.createElementNS('http://www.w3.org/2000/svg', 'text')
    text.setAttribute('fill', '#fff')
    text.setAttribute('x', '5')
    text.setAttribute('y', '15')
    text.textContent = title
    g.appendChild(text)

    return new SvgVisual(g)
  }
}
```

**Usage:**
```typescript
const groupNode = graph.createGroupNode({
  style: new CustomGroupNodeStyle(),
  tag: { title: 'My Group' }
})

// Add children
graph.createNode({ parent: groupNode })
```

## Example 5: Folder Tab Group Style

```typescript
export class FolderGroupStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const tabWidth = 60
    const tabHeight = 20
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Create folder shape with tab
    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
    const pathData = `
      M 0 ${tabHeight}
      L 0 0
      L ${tabWidth} 0
      L ${tabWidth} ${tabHeight}
      L ${width} ${tabHeight}
      L ${width} ${height}
      L 0 ${height}
      Z
    `
    path.setAttribute('d', pathData)
    path.setAttribute('fill', node.tag?.color ?? '#0b7189')
    path.setAttribute('stroke', '#333')
    g.appendChild(path)

    // Title on tab
    if (node.tag?.title) {
      const text = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      text.setAttribute('x', '5')
      text.setAttribute('y', '14')
      text.setAttribute('fill', '#fff')
      text.textContent = node.tag.title
      g.appendChild(text)
    }

    return new SvgVisual(g)
  }
}
```

## Example 6: Collapsible Group (Folding Support)

```typescript
export class CollapsibleGroupStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Check if group is collapsed
    const graph = context.canvasComponent?.graph
    const isCollapsed = graph?.isGroupNode(node) && graph.foldingView?.isExpanded(node) === false

    // Different rendering for collapsed vs expanded
    if (isCollapsed) {
      // Collapsed: smaller, different color
      const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
      rect.setAttribute('width', String(width))
      rect.setAttribute('height', String(height))
      rect.setAttribute('fill', '#888')
      rect.setAttribute('stroke', '#333')
      g.appendChild(rect)

      // Collapsed indicator
      const icon = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      icon.setAttribute('x', String(width / 2))
      icon.setAttribute('y', String(height / 2))
      icon.setAttribute('text-anchor', 'middle')
      icon.textContent = '+'
      g.appendChild(icon)
    } else {
      // Expanded: normal group rendering
      const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
      rect.setAttribute('width', String(width))
      rect.setAttribute('height', String(height))
      rect.setAttribute('fill', '#e0e0e0')
      rect.setAttribute('stroke', '#999')
      g.appendChild(rect)
    }

    return new SvgVisual(g)
  }
}
```

## Example 7: Performance Optimized isVisible

```typescript
export class PerformanceNodeStyle extends NodeStyleBase {
  protected isVisible(
    context: ICanvasContext,
    rectangle: Rect,
    node: INode
  ): boolean {
    // Quick geometric check - very fast
    const layout = node.layout

    // Check if completely outside viewport (quick rejection)
    if (
      layout.x + layout.width < rectangle.x ||
      layout.x > rectangle.x + rectangle.width ||
      layout.y + layout.height < rectangle.y ||
      layout.y > rectangle.y + rectangle.height
    ) {
      return false
    }

    return true
  }
}
```

## Example 8: Asymmetric Bounds (Different render vs layout)

```typescript
export class ShadowNodeStyle extends NodeStyleBase {
  private shadowOffset = 5

  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Shadow (below and right)
    const shadow = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    shadow.setAttribute('x', String(this.shadowOffset))
    shadow.setAttribute('y', String(this.shadowOffset))
    shadow.setAttribute('width', String(width))
    shadow.setAttribute('height', String(height))
    shadow.setAttribute('fill', '#00000040')
    g.appendChild(shadow)

    // Main shape
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', '#0b7189')
    g.appendChild(rect)

    return new SvgVisual(g)
  }

  protected getBounds(context: ICanvasContext, node: INode): Rect {
    const layout = node.layout.toRect()
    // Include shadow in bounds
    return new Rect(
      layout.x,
      layout.y,
      layout.width + this.shadowOffset,
      layout.height + this.shadowOffset
    )
  }
}
```

## Example 9: Dynamic Bounds Based on Zoom

```typescript
export class DetailNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const zoom = context.zoom
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Main shape
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('width', String(width))
    rect.setAttribute('height', String(height))
    rect.setAttribute('fill', '#0b7189')
    g.appendChild(rect)

    // Show details only when zoomed in
    if (zoom > 0.5) {
      const details = document.createElementNS('http://www.w3.org/2000/svg', 'text')
      details.setAttribute('x', '5')
      details.setAttribute('y', '15')
      details.textContent = 'Details'
      g.appendChild(details)
    }

    return new SvgVisual(g)
  }

  protected getBounds(context: ICanvasContext, node: INode): Rect {
    // Bounds don't change with zoom
    return node.layout.toRect()
  }
}
```

## Common Patterns

### Simple Viewport Culling
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return node.layout.toRect().intersects(rectangle)
}
```

### With Custom Bounds
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return this.getBounds(context, node).intersects(rectangle)
}
```

### Enlarge Bounds Uniformly
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  return node.layout.toRect().getEnlarged(padding)
}
```

### Asymmetric Bounds
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const layout = node.layout
  return new Rect(
    layout.x - leftPadding,
    layout.y - topPadding,
    layout.width + leftPadding + rightPadding,
    layout.height + topPadding + bottomPadding
  )
}
```
