# yFiles Init - API Reference

Common patterns and API usage for initialization.

## GraphComponent Constructor Options

### Basic (selector string)
```typescript
new GraphComponent('#graphComponent')
new GraphComponent('.graph-container')
```

### With HTMLElement
```typescript
const element = document.getElementById('graph')
new GraphComponent(element)
```

### With configuration object
```typescript
new GraphComponent({
  selector: '#graphComponent',
  graph: customGraph,
  inputMode: new GraphViewerInputMode(),
  maximumZoom: 4,
  minimumZoom: 0.1
})
```

## Input Mode Options

### GraphEditorInputMode (Full Editing)
```typescript
graphComponent.inputMode = new GraphEditorInputMode({
  allowCreateNode: true,
  allowCreateEdge: true,
  allowEditLabel: true,
  deletableItems: 'all'
})
```

### GraphViewerInputMode (Read-Only)
```typescript
graphComponent.inputMode = new GraphViewerInputMode({
  clickableItems: 'node',
  focusableItems: 'node',
  selectableItems: 'none'
})
```

## Style Configuration

### Node Styles
```typescript
import { ShapeNodeStyle, RectangleNodeStyle } from '@yfiles/yfiles'

graph.nodeDefaults.style = new ShapeNodeStyle({
  shape: 'ellipse', // or 'rectangle', 'round-rectangle', 'triangle'
  fill: '#0b7189',
  stroke: '2px #042d37'
})
```

### Edge Styles
```typescript
import { PolylineEdgeStyle, Arrow, ArrowType } from '@yfiles/yfiles'

graph.edgeDefaults.style = new PolylineEdgeStyle({
  stroke: '2px #662b00',
  targetArrow: new Arrow({
    type: ArrowType.TRIANGLE,
    fill: '#662b00'
  })
})
```

### Label Styles
```typescript
import { DefaultLabelStyle } from '@yfiles/yfiles'

graph.nodeDefaults.labels.style = new DefaultLabelStyle({
  font: '12px Arial',
  textFill: '#000000',
  backgroundFill: '#ffffff'
})
```

## License Import Paths

Relative paths from demo location to `lib/license.json`:

| Demo Location | Import Path |
|---------------|-------------|
| `demos-ts/category/demo/` | `../../../lib/license.json` |
| `demos-ts/demo/` | `../../lib/license.json` |
| `demos-js/category/demo/` | `../../../lib/license.json` |
| Custom location | Adjust as needed |

## Common Import Patterns

### Minimal imports
```typescript
import { GraphComponent, License } from '@yfiles/yfiles'
```

### With editing
```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License
} from '@yfiles/yfiles'
```

### With styling
```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License,
  ShapeNodeStyle,
  PolylineEdgeStyle,
  DefaultLabelStyle
} from '@yfiles/yfiles'
```

### With layout
```typescript
import {
  GraphComponent,
  License,
  HierarchicalLayout,
  LayoutExecutor
} from '@yfiles/yfiles'
```

### With geometry
```typescript
import {
  GraphComponent,
  License,
  Rect,
  Point,
  Size
} from '@yfiles/yfiles'
```

## TypeScript Configuration

Demos typically inherit from root `tsconfig.json`. Individual demos may override:

```json
{
  "extends": "../../tsconfig.json",
  "compilerOptions": {
    "outDir": "./dist"
  },
  "include": ["*.ts"]
}
```

## Testing the Setup

After creating files, verify:

1. **Files exist**: `index.html`, `index.ts` (or `.js`), optional `README.md`
2. **License loads**: No console errors about license
3. **GraphComponent renders**: Visible viewport in browser
4. **Interaction works**: Can create nodes/edges (if using GraphEditorInputMode)

Common errors:
- `License not valid`: Check license import path
- `GraphComponent is not a constructor`: Check imports
- Blank screen: Check CSS selector matches HTML element ID
