# Configurable Custom Node Styles - Reference

## Constructor Configuration

### Basic Pattern
```typescript
export class CustomNodeStyle extends NodeStyleBase {
  constructor(public fillColor: string = '#0b7189') {
    super()
  }
}
```

### Multiple Parameters
```typescript
export class CustomNodeStyle extends NodeStyleBase {
  constructor(
    public fillColor: string = '#0b7189',
    public strokeColor: string = '#333',
    public strokeWidth: number = 2
  ) {
    super()
  }
}
```

### With Options Object
```typescript
type StyleOptions = {
  fillColor?: string
  strokeColor?: string
  strokeWidth?: number
}

export class CustomNodeStyle extends NodeStyleBase {
  private options: Required<StyleOptions>

  constructor(options: StyleOptions = {}) {
    super()
    this.options = {
      fillColor: options.fillColor ?? '#0b7189',
      strokeColor: options.strokeColor ?? '#333',
      strokeWidth: options.strokeWidth ?? 2
    }
  }
}
```

## node.tag Data Binding

### Recommended Tag Structure

```typescript
// Define type for type safety
type NodeData = {
  color?: string
  title?: string
  status?: 'active' | 'inactive'
  metadata?: Record<string, any>
}

// Use in style
const data = node.tag as NodeData | undefined
const color = data?.color ?? defaultColor
```

### Common Tag Patterns

**Simple properties:**
```typescript
node.tag = { color: '#ff0000', title: 'Node 1' }
```

**Nested data:**
```typescript
node.tag = {
  style: { color: '#ff0000', size: 'large' },
  data: { id: 123, name: 'Item' }
}
```

**Business objects:**
```typescript
class Person {
  constructor(public name: string, public age: number) {}
}

node.tag = new Person('Alice', 30)
```

## TextRenderSupport API

### addText Method

```typescript
TextRenderSupport.addText({
  targetElement: svgTextElement,
  text: string,
  font: Font,
  wrapping?: TextWrapping,
  maximumSize?: Size,
  ...
})
```

### Font Class

```typescript
import { Font, FontWeight, FontStyle } from '@yfiles/yfiles'

// Basic
new Font('sans-serif', 12)

// With weight
new Font('Arial', 14, FontWeight.BOLD)

// With style
new Font('Arial', 14, FontWeight.NORMAL, FontStyle.ITALIC)

// Full constructor
new Font({
  fontFamily: 'Arial',
  fontSize: 14,
  fontWeight: FontWeight.BOLD,
  fontStyle: FontStyle.NORMAL
})
```

### Font Weights
- `FontWeight.NORMAL` (400)
- `FontWeight.BOLD` (700)
- `FontWeight.EXTRA_LIGHT` (200)
- `FontWeight.LIGHT` (300)
- `FontWeight.MEDIUM` (500)
- `FontWeight.SEMI_BOLD` (600)
- `FontWeight.EXTRA_BOLD` (800)
- `FontWeight.BLACK` (900)

### Text Wrapping Options

```typescript
import { TextWrapping } from '@yfiles/yfiles'

TextWrapping.NONE                   // No wrapping
TextWrapping.WRAP_CHARACTER         // Wrap at any character
TextWrapping.WRAP_WORD              // Wrap at word boundaries
TextWrapping.WRAP_CHARACTER_ELLIPSIS // Wrap with ellipsis
TextWrapping.WRAP_WORD_ELLIPSIS     // Wrap words with ellipsis
```

### Maximum Size

```typescript
import { Size } from '@yfiles/yfiles'

TextRenderSupport.addText({
  targetElement: text,
  text: 'Long text...',
  font: new Font('sans-serif', 12),
  maximumSize: new Size(100, 50) // width, height
})
```

## Configuration Priority

```typescript
// Priority order (highest to lowest):
// 1. node.tag (per-node override)
// 2. Constructor parameters (style defaults)
// 3. Hard-coded fallbacks

const color = node.tag?.color ?? this.fillColor ?? '#0b7189'
```

## Caching Configuration Data

```typescript
type Cache = {
  width: number
  height: number
  fillColor: string
  title: string
  showBadge: boolean
}

// In createVisual
const fillColor = node.tag?.color ?? this.defaultColor
const title = node.tag?.title ?? ''
const showBadge = node.tag?.showBadge ?? false

return SvgVisual.from(element, {
  width,
  height,
  fillColor,
  title,
  showBadge
})

// In updateVisual - check each property
if (fillColor !== cache.fillColor) {
  // Update color
}

if (title !== cache.title) {
  // Update text
}

if (showBadge !== cache.showBadge) {
  // Structural change - recreate
  return this.createVisual(context, node)
}
```

## Performance Considerations

### Expensive Operations to Cache
- Text measurement
- Path calculations
- Color parsing
- Image loading

### When to Recreate vs Update
- **Recreate** if: Number of elements changes (badge added/removed, text appears/disappears)
- **Update** if: Properties change (color, size, position, text content)

```typescript
protected updateVisual(
  context: IRenderContext,
  oldVisual: CustomVisual,
  node: INode
): CustomVisual {
  // Check structural changes first
  if (structureChanged) {
    return this.createVisual(context, node)
  }

  // Otherwise update properties
  // ...
  return oldVisual
}
```

## Common Patterns

### Safe Property Access
```typescript
const color = node.tag?.color ?? defaultColor
const title = node.tag?.title ?? ''
const value = node.tag?.data?.value ?? 0
```

### Type Guards
```typescript
type NodeData = { color?: string }

function isNodeData(tag: any): tag is NodeData {
  return tag && typeof tag === 'object'
}

const data = isNodeData(node.tag) ? node.tag : {}
```

### Mutable vs Immutable Updates
```typescript
// Mutable (modifies cache)
cache.fillColor = newColor

// Immutable (replaces cache)
oldVisual.tag = { ...cache, fillColor: newColor }
```

## Text Positioning

```typescript
// Position text element
const text = document.createElementNS('http://www.w3.org/2000/svg', 'text')

// Option 1: setAttribute
text.setAttribute('x', '10')
text.setAttribute('y', '20')

// Option 2: SvgVisual.setTranslate
SvgVisual.setTranslate(text, 10, 20)

// Add text content with TextRenderSupport
TextRenderSupport.addText({ targetElement: text, ...options })
```

## Multiple Text Elements

```typescript
const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')

// Title
const titleText = document.createElementNS('http://www.w3.org/2000/svg', 'text')
SvgVisual.setTranslate(titleText, 10, 15)
TextRenderSupport.addText({
  targetElement: titleText,
  text: node.tag?.title ?? '',
  font: new Font('sans-serif', 14, FontWeight.BOLD)
})

// Subtitle
const subtitleText = document.createElementNS('http://www.w3.org/2000/svg', 'text')
SvgVisual.setTranslate(subtitleText, 10, 35)
TextRenderSupport.addText({
  targetElement: subtitleText,
  text: node.tag?.subtitle ?? '',
  font: new Font('sans-serif', 10)
})

g.appendChild(titleText)
g.appendChild(subtitleText)
```
