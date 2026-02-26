# Node Style Interaction - Reference

## isHit() Method

### Signature
```typescript
protected isHit(
  context: IInputModeContext,
  location: Point,
  node: INode
): boolean
```

### Parameters

**context: IInputModeContext**
- Provides `hitTestRadius` property
- Tolerance area around shape edges
- Typical value: 3-5 pixels

**location: Point**
- Click/touch point in world coordinates
- Has `x` and `y` properties
- Has `distanceTo(other: Point)` method

**node: INode**
- The node being tested
- Access layout via `node.layout`
- Access data via `node.tag`

### Return Value
- `true`: Point hits the node
- `false`: Point misses the node

### Default Implementation
```typescript
// NodeStyleBase default
protected isHit(
  context: IInputModeContext,
  location: Point,
  node: INode
): boolean {
  return node.layout.toRect().contains(location, context.hitTestRadius)
}
```

## getOutline() Method

### Signature
```typescript
protected getOutline(node: INode): GeneralPath | null
```

### Purpose
- Defines shape boundary for edge cropping
- Edges connect to this outline, not bounding box
- Also used by some selection/highlight indicators

### Return Value
- GeneralPath describing the node's outline
- `null` if using default (bounding box)

### Default Implementation
Returns `null` (uses bounding box).

## GeneralPath API

### Creating Paths

```typescript
import { GeneralPath } from '@yfiles/yfiles'

const path = new GeneralPath()
```

### Line Commands

```typescript
// Move to point without drawing
path.moveTo(x, y)
path.moveTo(point)

// Line to point
path.lineTo(x, y)
path.lineTo(point)

// Close path (line back to start)
path.close()
```

### Curve Commands

```typescript
// Quadratic Bezier curve
path.quadTo(controlX, controlY, endX, endY)

// Cubic Bezier curve
path.cubicTo(control1X, control1Y, control2X, control2Y, endX, endY)
```

### Shape Helpers

```typescript
import { Rect, Point } from '@yfiles/yfiles'

// Rectangle
path.appendRectangle(rect, closePath: boolean)

// Ellipse
path.appendEllipse(rect, closePath: boolean)

// Rounded rectangle
path.appendRoundedRectangle(rect, radius, closePath: boolean)
```

### Querying Paths

```typescript
// Check if point is inside
path.areaContains(point, tolerance?)

// Get bounding box
path.getBounds()

// Get path length
path.getLength()

// Get point at distance along path
path.getPointAt(distance)
```

## GeometryUtilities

Helpful geometry functions for hit testing.

```typescript
import { GeometryUtilities } from '@yfiles/yfiles'

// Ellipse containment
GeometryUtilities.ellipseContains(
  ellipseBounds: Rect,
  point: Point,
  tolerance?: number
): boolean

// Polygon containment
GeometryUtilities.polygonContains(
  polygon: Point[],
  point: Point
): boolean

// Rectangle containment
GeometryUtilities.rectangleContains(
  rect: Rect,
  point: Point,
  tolerance?: number
): boolean

// Line segment intersection
GeometryUtilities.getSegmentIntersection(
  line1Start: Point,
  line1End: Point,
  line2Start: Point,
  line2End: Point
): Point | null
```

## Common Shapes

### Rectangle
```typescript
protected getOutline(node: INode): GeneralPath {
  const path = new GeneralPath()
  path.appendRectangle(node.layout.toRect(), false)
  return path
}
```

### Rounded Rectangle
```typescript
protected getOutline(node: INode): GeneralPath {
  const path = new GeneralPath()
  const cornerRadius = 10
  path.appendRoundedRectangle(node.layout.toRect(), cornerRadius, false)
  return path
}
```

### Ellipse/Circle
```typescript
protected getOutline(node: INode): GeneralPath {
  const path = new GeneralPath()
  path.appendEllipse(node.layout.toRect(), false)
  return path
}
```

### Polygon
```typescript
protected getOutline(node: INode): GeneralPath {
  const points = this.getPolygonPoints(node)
  const path = new GeneralPath()

  if (points.length > 0) {
    path.moveTo(points[0])
    for (let i = 1; i < points.length; i++) {
      path.lineTo(points[i])
    }
    path.close()
  }

  return path
}
```

### Custom Shape
```typescript
protected getOutline(node: INode): GeneralPath {
  const { x, y, width, height } = node.layout
  const path = new GeneralPath()

  // Example: L-shape
  path.moveTo(x, y)
  path.lineTo(x + width / 2, y)
  path.lineTo(x + width / 2, y + height / 2)
  path.lineTo(x + width, y + height / 2)
  path.lineTo(x + width, y + height)
  path.lineTo(x, y + height)
  path.close()

  return path
}
```

## Performance Tips

1. **Quick rejection first**: Check bounding box before detailed checks
2. **Cache complex paths**: Store GeneralPath in visual cache if expensive
3. **Reuse getOutline()**: Use outline for both hit testing and edge cropping
4. **Avoid unnecessary calculations**: Don't recalculate on every hit test

## Hit Test Radius

The `hitTestRadius` defines how close a click needs to be:

```typescript
// Exact hit (no tolerance)
if (shape.contains(location)) { ... }

// With tolerance
if (shape.contains(location, context.hitTestRadius)) { ... }
```

Typical radius: 3-5 pixels, configurable via `GraphEditorInputMode.hitTestRadius`.

## Edge Cropping Behavior

When `getOutline()` returns:
- **null**: Edges crop at bounding box
- **GeneralPath**: Edges crop at outline boundary

```typescript
// Without getOutline: edges go to bounding box corners
// With getOutline: edges stop at actual shape boundary
```

## Combining with Visual

Ensure visual matches outline:

```typescript
// Visual creation
protected createVisual(...): SvgVisual {
  // Create SVG matching the outline shape
}

// Outline
protected getOutline(node: INode): GeneralPath {
  // Return path matching SVG shape
}

// Hit testing
protected isHit(...): boolean {
  const outline = this.getOutline(node)
  return outline.areaContains(location, context.hitTestRadius)
}
```

## Common Patterns

### Pattern 1: Simple Shape
```typescript
// Both use same shape logic
protected getOutline(node: INode): GeneralPath {
  return this.createShapePath(node.layout)
}

protected isHit(...): boolean {
  return this.getOutline(node).areaContains(location, context.hitTestRadius)
}
```

### Pattern 2: Complex Shape with Quick Rejection
```typescript
protected isHit(...): boolean {
  // Quick rejection
  if (!node.layout.toRect().contains(location, context.hitTestRadius)) {
    return false
  }

  // Detailed check
  return this.getOutline(node).areaContains(location, context.hitTestRadius)
}
```

### Pattern 3: Asymmetric (Different Hit vs Outline)
```typescript
// Hit testing: generous (easier to click)
protected isHit(...): boolean {
  const bounds = node.layout.toRect().getEnlarged(5)
  return bounds.contains(location)
}

// Outline: precise (for edges)
protected getOutline(node: INode): GeneralPath {
  return this.createPreciseOutline(node)
}
```
