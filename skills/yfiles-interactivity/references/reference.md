# User Interactivity - Reference

## Tooltips API

### Event: query-item-tool-tip

**Fired on:** GraphEditorInputMode, GraphViewerInputMode

**Event Args:** QueryItemToolTipEventArgs

```typescript
inputMode.addEventListener('query-item-tool-tip', (evt: QueryItemToolTipEventArgs) => {
  // evt.item: IModelItem | null - The item being hovered
  // evt.queryLocation: Point - Mouse position in world coordinates
  // evt.toolTip: string | HTMLElement - Set tooltip content
  // evt.handled: boolean - Set to true to indicate tooltip was set
})
```

### ToolTipInputMode Configuration

Access via `inputMode.toolTipInputMode`

**Properties:**

```typescript
toolTipInputMode.toolTipLocationOffset = new Point(x, y)  // Offset from mouse
toolTipInputMode.delay = TimeSpan.fromMilliseconds(500)   // Show delay
toolTipInputMode.duration = TimeSpan.fromSeconds(5)       // Display duration
toolTipInputMode.toolTipParentElement = element           // Parent container
```

### Tooltip Content Types

**String:**
```typescript
evt.toolTip = 'Simple text tooltip'
```

**HTML Element:**
```typescript
const div = document.createElement('div')
div.innerHTML = '<h4>Title</h4><p>Content</p>'
evt.toolTip = div
```

### Which Items Show Tooltips

```typescript
inputMode.toolTipItems = GraphItemTypes.NODE | GraphItemTypes.EDGE
```

## Context Menus API

### Event: populate-item-context-menu

**Fired on:** GraphEditorInputMode, GraphViewerInputMode

**Event Args:** PopulateItemContextMenuEventArgs

```typescript
inputMode.addEventListener(
  'populate-item-context-menu',
  (evt: PopulateItemContextMenuEventArgs<IModelItem>) => {
    // evt.item: IModelItem | null - The item clicked
    // evt.queryLocation: Point - Click position in world coordinates
    // evt.contextMenu: ContextMenuContent[] - Set menu items
    // evt.handled: boolean - Set to true to show menu
  }
)
```

### Context Menu Item Format

```typescript
interface ContextMenuContent {
  label: string              // Display text
  action: () => void        // Callback when clicked
  icon?: string             // Optional icon URL (CSS format)
  disabled?: boolean        // Optional disabled state
}
```

**Example:**
```typescript
evt.contextMenu = [
  {
    label: 'Delete',
    action: () => graph.remove(evt.item),
    icon: 'url("./delete.svg")',
    disabled: false
  }
]
```

### Which Items Show Context Menus

```typescript
inputMode.contextMenuItems = GraphItemTypes.NODE | GraphItemTypes.EDGE | GraphItemTypes.LABEL
```

### Custom Context Menu Predicate

```typescript
inputMode.populateContextMenuPredicate = (item: IModelItem) => {
  // Return true to allow context menu for this item
  return item instanceof INode && item.tag?.allowContextMenu
}
```

## Click Events API

### Event: item-clicked

```typescript
inputMode.addEventListener('item-clicked', (evt: ItemClickedEventArgs<IModelItem>) => {
  // evt.item: IModelItem - The clicked item
  // evt.location: Point - Click position in world coordinates
  // evt.modifiers: ModifierKeys - Ctrl, Shift, Alt state
  // evt.handled: boolean - Set to true to prevent default
})
```

### Event: item-double-clicked

```typescript
inputMode.addEventListener('item-double-clicked', (evt: ItemClickedEventArgs<IModelItem>) => {
  // Same properties as item-clicked
  // Default: starts label editing on nodes
  evt.handled = true  // Prevent label editing
})
```

### Event: item-left-clicked

```typescript
inputMode.addEventListener('item-left-clicked', (evt: ItemClickedEventArgs<IModelItem>) => {
  // Fired before item-clicked for left button specifically
})
```

### Event: item-right-clicked

```typescript
inputMode.addEventListener('item-right-clicked', (evt: ItemClickedEventArgs<IModelItem>) => {
  // Fired before item-clicked for right button specifically
})
```

### Event: canvas-clicked

```typescript
inputMode.addEventListener('canvas-clicked', (evt: ClickEventArgs) => {
  // Clicked on empty canvas (no item)
  // evt.location: Point - Click position
  // Default: creates new node in GraphEditorInputMode
  evt.handled = true  // Prevent node creation
})
```

### Modifier Keys

```typescript
import { ModifierKeys } from '@yfiles/yfiles'

ModifierKeys.NONE       // No modifiers
ModifierKeys.CONTROL    // Ctrl key
ModifierKeys.SHIFT      // Shift key
ModifierKeys.ALT        // Alt key

// Check modifier:
if (evt.modifiers === ModifierKeys.CONTROL) {
  // Ctrl was pressed
}

// Check multiple:
if (evt.modifiers === (ModifierKeys.CONTROL | ModifierKeys.SHIFT)) {
  // Ctrl+Shift
}
```

### Clickable Items Configuration

```typescript
inputMode.clickableItems = GraphItemTypes.NODE | GraphItemTypes.EDGE
inputMode.clickablePredicate = (item: IModelItem) => {
  return item instanceof INode && !item.tag?.disabled
}
```

## Graph Search API

### Highlights Manager

Access via `graphComponent.highlights`

**Methods:**

```typescript
// Add item to highlights
graphComponent.highlights.add(item: IModelItem)

// Remove item from highlights
graphComponent.highlights.remove(item: IModelItem)

// Clear all highlights
graphComponent.highlights.clear()

// Check if highlighted
graphComponent.highlights.contains(item: IModelItem): boolean
```

### Custom Highlight Style

```typescript
import { NodeStyleIndicatorRenderer, ShapeNodeStyle } from '@yfiles/yfiles'

const highlightStyle = new NodeStyleIndicatorRenderer({
  nodeStyle: new ShapeNodeStyle({
    shape: 'round-rectangle',
    stroke: '3px #0B7189',
    fill: 'transparent'
  }),
  margins: 7
})

graphComponent.graph.decorator.nodes.highlightRenderer.addConstant(highlightStyle)
```

### Search Pattern

```typescript
function searchAndHighlight(query: string): void {
  const highlights = graphComponent.highlights
  highlights.clear()

  if (query.trim() === '') {
    return
  }

  for (const node of graphComponent.graph.nodes) {
    if (matchesQuery(node, query)) {
      highlights.add(node)
    }
  }
}

function matchesQuery(node: INode, query: string): boolean {
  const lowerQuery = query.toLowerCase()

  // Search in labels
  for (const label of node.labels) {
    if (label.text.toLowerCase().includes(lowerQuery)) {
      return true
    }
  }

  // Search in tag
  if (node.tag) {
    const tagString = JSON.stringify(node.tag).toLowerCase()
    if (tagString.includes(lowerQuery)) {
      return true
    }
  }

  return false
}
```

## GraphOverviewComponent API

### Constructor

```typescript
// With div element
const overview = new GraphOverviewComponent(divElement: HTMLElement, graphComponent: GraphComponent)

// With selector string
const overview = new GraphOverviewComponent('overviewDiv', graphComponent)

// Just selector (no graphComponent yet)
const overview = new GraphOverviewComponent('overviewDiv')
overview.graphComponent = graphComponent  // Set later
```

### Properties

```typescript
// The main graph component to observe
overview.graphComponent: GraphComponent | null

// The overview's input mode
overview.overviewInputMode: OverviewInputMode

// The renderer for the overview visualization
overview.graphOverviewRenderer: GraphOverviewRenderer

// HTML element containing the overview
overview.htmlElement: HTMLElement
```

### Customizing Overview Visualization

```typescript
import { GraphOverviewRenderer } from '@yfiles/yfiles'

class CustomOverviewRenderer extends GraphOverviewRenderer {
  paintNode(context: IRenderContext, ctx: CanvasRenderingContext2D, node: INode): void {
    // Custom node rendering
    const layout = node.layout
    ctx.fillStyle = '#0B7189'
    ctx.fillRect(layout.x, layout.y, layout.width, layout.height)
  }

  paintEdge(context: IRenderContext, ctx: CanvasRenderingContext2D, edge: IEdge): void {
    // Custom edge rendering
    const sourcePort = edge.sourcePort!.location
    const targetPort = edge.targetPort!.location
    ctx.strokeStyle = '#333'
    ctx.beginPath()
    ctx.moveTo(sourcePort.x, sourcePort.y)
    ctx.lineTo(targetPort.x, targetPort.y)
    ctx.stroke()
  }
}

overview.graphOverviewRenderer = new CustomOverviewRenderer()
```

## Selection API

### Selection Events

```typescript
// Item added to selection
graphComponent.selection.addEventListener('item-added', (evt: ItemEventArgs<IModelItem>) => {
  console.log('Selected:', evt.item)
})

// Item removed from selection
graphComponent.selection.addEventListener('item-removed', (evt: ItemEventArgs<IModelItem>) => {
  console.log('Deselected:', evt.item)
})

// Selection cleared
graphComponent.selection.addEventListener('item-removed', (evt) => {
  if (graphComponent.selection.size === 0) {
    console.log('Selection cleared')
  }
})
```

### Current Item Changed

```typescript
// Focused item changed (not the same as selection)
graphComponent.addEventListener('current-item-changed', (evt) => {
  const currentItem = graphComponent.currentItem
  console.log('Current item:', currentItem)
})
```

### Multi-Selection Finished

```typescript
// Fired after marquee/lasso selection completes
inputMode.addEventListener('multi-selection-finished', (evt: SelectionEventArgs<IModelItem>) => {
  console.log('Selected items:', evt.selection.toArray())
})
```

### Selection Properties

```typescript
// Selection manager
const selection = graphComponent.selection

// Selected items
selection.nodes: ISelectionModel<INode>
selection.edges: ISelectionModel<IEdge>
selection.labels: ISelectionModel<ILabel>
selection.ports: ISelectionModel<IPort>
selection.bends: ISelectionModel<IBend>

// Total selection size
selection.size: number

// Check if selected
selection.contains(item: IModelItem): boolean

// Modify selection
selection.add(item: IModelItem)
selection.remove(item: IModelItem)
selection.clear()
selection.toggle(item: IModelItem)

// Current (focused) item
graphComponent.currentItem: IModelItem | null
```

## Hover Events API

### ItemHoverInputMode

```typescript
const inputMode = new GraphEditorInputMode()

// Enable hover
inputMode.itemHoverInputMode.enabled = true

// Which items trigger hover
inputMode.itemHoverInputMode.hoverItems = GraphItemTypes.NODE | GraphItemTypes.EDGE

// Hover cursor
inputMode.itemHoverInputMode.hoverCursor = Cursor.POINTER
```

### Event: hovered-item-changed

```typescript
inputMode.itemHoverInputMode.addEventListener('hovered-item-changed', (evt: HoveredItemChangedEventArgs) => {
  // evt.item: IModelItem | null - Currently hovered item (null if none)
  // evt.oldItem: IModelItem | null - Previously hovered item

  if (evt.item) {
    console.log('Hovering:', evt.item)
  } else {
    console.log('Hover ended')
  }
})
```

## Common Configuration Patterns

### Disable Default Behaviors

```typescript
// Disable label editing on double-click
inputMode.allowEditLabelOnDoubleClick = false

// Disable node creation on canvas click
inputMode.allowCreateNode = false

// Disable marquee selection
inputMode.marqueeSelectionInputMode.enabled = false
```

### Configure Tooltip Delay

```typescript
// Fast tooltips
inputMode.toolTipInputMode.delay = TimeSpan.fromMilliseconds(200)

// Long display
inputMode.toolTipInputMode.duration = TimeSpan.fromSeconds(10)

// No auto-hide
inputMode.toolTipInputMode.duration = TimeSpan.INFINITE
```

### Context Menu for Specific Types

```typescript
// Only show context menu for nodes
inputMode.contextMenuItems = GraphItemTypes.NODE

// Custom predicate for more control
inputMode.populateContextMenuPredicate = (item) => {
  return item instanceof INode && !item.tag?.locked
}
```

### Search with Zoom to Results

```typescript
function searchAndZoomTo(query: string): void {
  searchAndHighlight(query)

  const highlightedNodes = graphComponent.graph.nodes.filter(node =>
    graphComponent.highlights.contains(node)
  )

  if (highlightedNodes.size > 0) {
    graphComponent.zoomToAnimated(
      graphComponent.selection.getContentBounds(),
      Insets.from(20)
    )
  }
}
```

### Details Panel with Multiple Selection

```typescript
graphComponent.selection.addEventListener('item-added', () => {
  updateDetailsPanel()
})

graphComponent.selection.addEventListener('item-removed', () => {
  updateDetailsPanel()
})

function updateDetailsPanel(): void {
  const nodes = graphComponent.selection.nodes
  const edges = graphComponent.selection.edges

  if (nodes.size === 1 && edges.size === 0) {
    showNodeDetails(nodes.first()!)
  } else if (nodes.size === 0 && edges.size === 1) {
    showEdgeDetails(edges.first()!)
  } else if (nodes.size + edges.size > 1) {
    showMultipleSelection(nodes.size, edges.size)
  } else {
    showEmptySelection()
  }
}
```

## GraphItemTypes Enum

```typescript
import { GraphItemTypes } from '@yfiles/yfiles'

GraphItemTypes.NONE
GraphItemTypes.NODE
GraphItemTypes.EDGE
GraphItemTypes.LABEL
GraphItemTypes.PORT
GraphItemTypes.BEND
GraphItemTypes.ALL

// Combine with bitwise OR
GraphItemTypes.NODE | GraphItemTypes.EDGE
```

## TimeSpan

```typescript
import { TimeSpan } from '@yfiles/yfiles'

TimeSpan.fromMilliseconds(500)
TimeSpan.fromSeconds(5)
TimeSpan.fromMinutes(1)
TimeSpan.ZERO
TimeSpan.INFINITE

// Get values
timeSpan.totalMilliseconds: number
timeSpan.totalSeconds: number
```

## Best Practices

1. **Always check evt.handled** before setting tooltip/context menu
2. **Set evt.handled = true** after providing content
3. **Clear highlights** when appropriate to avoid confusion
4. **Use node.tag** for storing searchable business data
5. **Debounce search input** for better performance with large graphs
6. **Update details panels** on both selection and current-item-changed
7. **Disable default behaviors** you're replacing (e.g., node creation, label editing)
8. **Use type checks** (`instanceof`) when handling different item types
9. **Configure tooltip timing** based on your use case
10. **Provide visual feedback** for all interactive elements
