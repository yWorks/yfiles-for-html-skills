# Advanced Node Style Features - Reference

## isVisible() Method

### Signature
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean
```

### Purpose
Viewport culling optimization - determines if node should be rendered based on viewport.

### Parameters

**context: ICanvasContext**
- Provides rendering context information
- Access canvas component via `context.canvasComponent`

**rectangle: Rect**
- Current viewport bounds in world coordinates
- Use for intersection testing
- Has `x`, `y`, `width`, `height` properties

**node: INode**
- The node being tested for visibility
- Access layout via `node.layout`

### Return Value
- `true`: Node is visible, should be rendered
- `false`: Node is outside viewport, skip rendering

### Default Implementation
```typescript
// NodeStyleBase default
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return this.getBounds(context, node).intersects(rectangle)
}
```

### When to Override
- Custom rendering extends beyond `node.layout` bounds
- Optimization: skip complex calculations if definitely outside viewport
- Rendering includes elements that may extend node boundaries

### Optimization Strategies

**Quick Geometric Check (Fast)**
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  const layout = node.layout

  // Quick rejection - check if completely outside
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
```

**Using Node Layout Bounds**
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return node.layout.toRect().intersects(rectangle)
}
```

**Using Custom Bounds**
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return this.getBounds(context, node).intersects(rectangle)
}
```

## getBounds() Method

### Signature
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect
```

### Purpose
Returns the actual rendering bounds of the node, including any visual elements that extend beyond the layout.

### Parameters

**context: ICanvasContext**
- Rendering context
- May be needed for zoom-dependent rendering

**node: INode**
- The node whose bounds are requested
- Access layout: `node.layout`
- Access data: `node.tag`

### Return Value
- `Rect` representing the complete visual bounds
- Should include all rendered elements (badges, shadows, effects)

### Default Implementation
```typescript
// NodeStyleBase default
protected getBounds(context: ICanvasContext, node: INode): Rect {
  return node.layout.toRect()
}
```

### When to Override
- Rendering includes badges, shadows, or effects beyond node layout
- Visual elements extend in specific directions
- Bounds depend on node state (node.tag)

### Common Patterns

**Uniform Enlargement**
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const padding = 10
  return node.layout.toRect().getEnlarged(padding)
}
```

**Asymmetric Bounds**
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

**State-Dependent Bounds**
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const layout = node.layout.toRect()

  if (node.tag?.showBadge) {
    return layout.getEnlarged(8)  // Include badge
  }

  return layout
}
```

**Shadow Bounds**
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const layout = node.layout
  const shadowOffset = 5

  return new Rect(
    layout.x,
    layout.y,
    layout.width + shadowOffset,
    layout.height + shadowOffset
  )
}
```

## Rect API

### Creating Rectangles
```typescript
import { Rect } from '@yfiles/yfiles'

// From coordinates
const rect = new Rect(x, y, width, height)

// From node layout
const rect = node.layout.toRect()
```

### Rectangle Operations
```typescript
// Enlarge uniformly
rect.getEnlarged(margin)

// Test intersection
rect.intersects(otherRect)

// Test containment
rect.contains(point)
rect.contains(point, tolerance)

// Get center
rect.center  // Point

// Access properties
rect.x, rect.y, rect.width, rect.height
rect.topLeft, rect.topRight, rect.bottomLeft, rect.bottomRight
```

## Group Node API

### Creating Group Nodes
```typescript
import { IGraph } from '@yfiles/yfiles'

// Create group node
const groupNode = graph.createGroupNode({
  style: new CustomGroupNodeStyle(),
  layout: new Rect(0, 0, 200, 200),
  tag: { title: 'Group Name' }
})

// Add child nodes
const child = graph.createNode({ parent: groupNode })

// Alternative: set parent later
graph.setParent(childNode, groupNode)
```

### Querying Group Hierarchy
```typescript
// Check if node is a group
graph.isGroupNode(node)

// Get children
graph.getChildren(groupNode)

// Get parent
const parent = graph.getParent(node)

// Get all descendants (recursive)
function getAllDescendants(graph: IGraph, groupNode: INode): INode[] {
  const descendants: INode[] = []
  const children = graph.getChildren(groupNode)

  for (const child of children) {
    descendants.push(child)
    if (graph.isGroupNode(child)) {
      descendants.push(...getAllDescendants(graph, child))
    }
  }

  return descendants
}
```

### Folding (Collapsible Groups)

```typescript
import { FoldingManager, IFoldingView } from '@yfiles/yfiles'

// Enable folding
const foldingManager = new FoldingManager(graph)
const foldingView = foldingManager.createFoldingView()
const viewGraph = foldingView.graph

// Check collapse state in style
protected createVisual(context: IRenderContext, node: INode): SvgVisual {
  const graph = context.canvasComponent?.graph
  const isCollapsed = graph?.foldingView?.isExpanded(node) === false

  // Render differently based on state
  if (isCollapsed) {
    // Collapsed rendering
  } else {
    // Expanded rendering
  }
}
```

## Performance Considerations

### isVisible() Performance

**Fast Path First**
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  // Quick rejection with simple arithmetic (fastest)
  const layout = node.layout
  if (
    layout.x + layout.width < rectangle.x ||
    layout.x > rectangle.x + rectangle.width
  ) {
    return false
  }

  // Detailed check only if quick rejection fails
  return this.getBounds(context, node).intersects(rectangle)
}
```

**Avoid Expensive Operations**
- Don't create new objects in isVisible() unless necessary
- Cache bounds if they don't change
- Use simple arithmetic over object creation

### getBounds() Performance

**Cache When Possible**
```typescript
// If bounds depend only on layout, don't recalculate
protected getBounds(context: ICanvasContext, node: INode): Rect {
  // Simple calculation - no caching needed
  return node.layout.toRect().getEnlarged(this.padding)
}
```

**Lazy Calculation**
```typescript
// Only calculate when needed
protected getBounds(context: ICanvasContext, node: INode): Rect {
  if (!node.tag?.hasBadge) {
    return node.layout.toRect()  // Fast path
  }

  return this.calculateBoundsWithBadge(node)  // Expensive path
}
```

## Common Patterns

### Pattern 1: Simple Viewport Culling
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return node.layout.toRect().intersects(rectangle)
}

// No need to override getBounds()
```

### Pattern 2: Custom Bounds with Viewport Culling
```typescript
protected isVisible(
  context: ICanvasContext,
  rectangle: Rect,
  node: INode
): boolean {
  return this.getBounds(context, node).intersects(rectangle)
}

protected getBounds(context: ICanvasContext, node: INode): Rect {
  return node.layout.toRect().getEnlarged(this.padding)
}
```

### Pattern 3: Asymmetric Bounds
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const layout = node.layout
  const shadowOffset = 5

  // Shadow only extends right and down
  return new Rect(
    layout.x,
    layout.y,
    layout.width + shadowOffset,
    layout.height + shadowOffset
  )
}
```

### Pattern 4: State-Dependent Bounds
```typescript
protected getBounds(context: ICanvasContext, node: INode): Rect {
  const layout = node.layout.toRect()

  // Check tag for additional visual elements
  if (node.tag?.showBadge) {
    return layout.getEnlarged(8)
  }

  return layout
}
```

### Pattern 5: Group Node Style
```typescript
export class CustomGroupNodeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const { x, y, width, height } = node.layout
    const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
    SvgVisual.setTranslate(g, x, y)

    // Background
    const background = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    background.setAttribute('width', String(width))
    background.setAttribute('height', String(height))
    background.setAttribute('fill', '#e0e0e0')
    background.setAttribute('stroke', '#999')
    g.appendChild(background)

    // Title bar
    const titleBar = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    titleBar.setAttribute('width', String(width))
    titleBar.setAttribute('height', '20')
    titleBar.setAttribute('fill', '#0b7189')
    g.appendChild(titleBar)

    return new SvgVisual(g)
  }
}
```

## Relationship Between Methods

```typescript
// These methods work together:

// 1. isVisible checks if rendering is needed
protected isVisible(context, rectangle, node): boolean {
  return this.getBounds(context, node).intersects(rectangle)
}

// 2. getBounds defines actual visual bounds
protected getBounds(context, node): Rect {
  // Return bounds including all visual elements
}

// 3. createVisual renders within those bounds
protected createVisual(context, node): SvgVisual {
  // Create visuals matching getBounds()
}
```

## Best Practices

1. **Consistency**: Ensure getBounds() matches what createVisual() actually renders
2. **Performance**: Keep isVisible() fast - it's called frequently
3. **Accuracy**: getBounds() should include all rendered elements
4. **Group Nodes**: Provide adequate space for child nodes
5. **Folding**: Check folding state when rendering collapsible groups
