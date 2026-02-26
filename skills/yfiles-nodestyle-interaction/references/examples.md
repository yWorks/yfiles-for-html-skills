# Node Style Interaction - Examples

## Example 1: Basic Hit Testing for Tab Shape

```typescript
import {
  NodeStyleBase,
  type IInputModeContext,
  type Point,
  type INode
} from '@yfiles/yfiles'

export class TabShapeNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const tabWidth = 50
    const tabHeight = 14

    // Check bounding box first (quick reject)
    if (!node.layout.toRect().contains(location, context.hitTestRadius)) {
      return false
    }

    const { x, y } = location
    const { x: layoutX, y: layoutY } = node.layout

    // Check upper-right corner exclusion (empty space)
    if (
      x > layoutX + tabWidth + context.hitTestRadius &&
      y < layoutY + tabHeight - context.hitTestRadius
    ) {
      return false
    }

    // Point is either in tab or main body
    return true
  }
}
```

## Example 2: Circular Hit Testing

```typescript
export class CircleNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const center = node.layout.center
    const radius = Math.min(node.layout.width, node.layout.height) / 2

    // Distance from center to click point
    const distance = center.distanceTo(location)

    // Hit if within radius + hitTestRadius
    return distance <= radius + context.hitTestRadius
  }
}
```

## Example 3: Elliptical Hit Testing with GeometryUtilities

```typescript
import { GeometryUtilities, Rect, Size } from '@yfiles/yfiles'

export class EllipseNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const { x, y, width, height } = node.layout
    const ellipseBounds = new Rect(x, y, width, height)

    return GeometryUtilities.ellipseContains(
      ellipseBounds,
      location,
      context.hitTestRadius
    )
  }
}
```

## Example 4: getOutline for Edge Cropping (Rectangle)

```typescript
import { GeneralPath, Rect } from '@yfiles/yfiles'

export class RectangleNodeStyle extends NodeStyleBase {
  protected getOutline(node: INode): GeneralPath {
    const { x, y, width, height } = node.layout
    const path = new GeneralPath()
    path.appendRectangle(new Rect(x, y, width, height), false)
    return path
  }
}
```

## Example 5: getOutline for Tab Shape

```typescript
export class TabShapeNodeStyle extends NodeStyleBase {
  protected getOutline(node: INode): GeneralPath {
    const { x, y, width, height } = node.layout
    const tabWidth = 50
    const tabHeight = 14

    const path = new GeneralPath()
    path.moveTo(x, y)
    path.lineTo(x + tabWidth, y)
    path.lineTo(x + tabWidth, y + tabHeight)
    path.lineTo(x + width, y + tabHeight)
    path.lineTo(x + width, y + height)
    path.lineTo(x, y + height)
    path.close()

    return path
  }
}
```

## Example 6: getOutline for Ellipse

```typescript
export class EllipseNodeStyle extends NodeStyleBase {
  protected getOutline(node: INode): GeneralPath {
    const { x, y, width, height } = node.layout
    const path = new GeneralPath()

    // appendEllipse creates proper elliptical path
    path.appendEllipse(new Rect(x, y, width, height), false)

    return path
  }
}
```

## Example 7: Combined isHit and getOutline

```typescript
export class CustomShapeStyle extends NodeStyleBase {
  protected createVisual(context: IRenderContext, node: INode): SvgVisual {
    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
    const { x, y, width, height } = node.layout

    path.setAttribute('d', this.createPathData(0, 0, width, height))
    path.setAttribute('fill', '#0b7189')
    path.setAttribute('stroke', '#333')

    SvgVisual.setTranslate(path, x, y)
    return new SvgVisual(path)
  }

  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const tabWidth = 50
    const tabHeight = 14

    if (!node.layout.toRect().contains(location, context.hitTestRadius)) {
      return false
    }

    const { x, y } = location
    const { x: layoutX, y: layoutY } = node.layout

    // Exclude upper-right corner
    if (
      x > layoutX + tabWidth + context.hitTestRadius &&
      y < layoutY + tabHeight - context.hitTestRadius
    ) {
      return false
    }

    return true
  }

  protected getOutline(node: INode): GeneralPath {
    const { x, y, width, height } = node.layout
    const tabWidth = 50
    const tabHeight = 14

    const path = new GeneralPath()
    path.moveTo(x, y)
    path.lineTo(x + tabWidth, y)
    path.lineTo(x + tabWidth, y + tabHeight)
    path.lineTo(x + width, y + tabHeight)
    path.lineTo(x + width, y + height)
    path.lineTo(x, y + height)
    path.close()

    return path
  }

  private createPathData(x: number, y: number, width: number, height: number): string {
    const tabWidth = 50
    const tabHeight = 14
    return `M ${x} ${y} h ${tabWidth} v ${tabHeight} h ${width - tabWidth} v ${height - tabHeight} h ${-width} z`
  }
}
```

## Example 8: Polygon Hit Testing

```typescript
import { GeometryUtilities, Point } from '@yfiles/yfiles'

export class PolygonNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const polygon = this.getPolygonPoints(node)

    // Check if point is inside polygon
    return GeometryUtilities.polygonContains(polygon, location)
  }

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

  private getPolygonPoints(node: INode): Point[] {
    const { x, y, width, height } = node.layout
    const cx = x + width / 2
    const cy = y + height / 2

    // Example: hexagon
    const points: Point[] = []
    for (let i = 0; i < 6; i++) {
      const angle = (Math.PI / 3) * i
      points.push(new Point(
        cx + (width / 2) * Math.cos(angle),
        cy + (height / 2) * Math.sin(angle)
      ))
    }
    return points
  }
}
```

## Example 9: Star Shape Hit Testing

```typescript
export class StarNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    const outline = this.getOutline(node)
    if (!outline) return false

    // Use outline to check containment
    return outline.areaContains(location, context.hitTestRadius)
  }

  protected getOutline(node: INode): GeneralPath {
    const { x, y, width, height } = node.layout
    const cx = x + width / 2
    const cy = y + height / 2
    const outerRadius = Math.min(width, height) / 2
    const innerRadius = outerRadius * 0.4

    const path = new GeneralPath()
    const points = 5

    for (let i = 0; i < points * 2; i++) {
      const angle = (Math.PI / points) * i - Math.PI / 2
      const radius = i % 2 === 0 ? outerRadius : innerRadius
      const px = cx + radius * Math.cos(angle)
      const py = cy + radius * Math.sin(angle)

      if (i === 0) {
        path.moveTo(px, py)
      } else {
        path.lineTo(px, py)
      }
    }

    path.close()
    return path
  }
}
```

## Example 10: Hit Testing with Tolerance

```typescript
export class ToleranceNodeStyle extends NodeStyleBase {
  protected isHit(
    context: IInputModeContext,
    location: Point,
    node: INode
  ): boolean {
    // Get node bounds with hit test radius expansion
    const bounds = node.layout.toRect()
    const expandedBounds = bounds.getEnlarged(context.hitTestRadius)

    // First check: expanded bounds (quick accept)
    if (!expandedBounds.contains(location)) {
      return false
    }

    // Second check: actual shape
    const outline = this.getOutline(node)
    return outline.areaContains(location, context.hitTestRadius)
  }

  protected getOutline(node: INode): GeneralPath {
    // Custom outline implementation
    const path = new GeneralPath()
    // ...
    return path
  }
}
```

## Common Patterns

### Quick Rejection Pattern
```typescript
protected isHit(
  context: IInputModeContext,
  location: Point,
  node: INode
): boolean {
  // Quick rejection: check bounding box first
  if (!node.layout.toRect().contains(location, context.hitTestRadius)) {
    return false
  }

  // Detailed check for custom shape
  // ...
  return true
}
```

### Using Outline for Hit Testing
```typescript
protected isHit(
  context: IInputModeContext,
  location: Point,
  node: INode
): boolean {
  const outline = this.getOutline(node)
  return outline ? outline.areaContains(location, context.hitTestRadius) : false
}
```

### Reusing Path Data
```typescript
private getShapePath(x: number, y: number, width: number, height: number): GeneralPath {
  const path = new GeneralPath()
  // Create shape
  return path
}

protected getOutline(node: INode): GeneralPath {
  const { x, y, width, height } = node.layout
  return this.getShapePath(x, y, width, height)
}

protected isHit(...): boolean {
  const outline = this.getOutline(node)
  return outline.areaContains(location, context.hitTestRadius)
}
```
