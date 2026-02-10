# User Interactivity - Examples

## Example 1: Basic Tooltip Setup

```typescript
import { GraphEditorInputMode, Point, TimeSpan } from '@yfiles/yfiles'

function initializeTooltips(graphComponent: GraphComponent): void {
  const inputMode = graphComponent.inputMode as GraphEditorInputMode

  // Configure tooltip behavior
  const toolTipInputMode = inputMode.toolTipInputMode
  toolTipInputMode.toolTipLocationOffset = new Point(15, 15)
  toolTipInputMode.delay = TimeSpan.fromMilliseconds(500)
  toolTipInputMode.duration = TimeSpan.fromSeconds(5)

  // Register tooltip provider
  inputMode.addEventListener('query-item-tool-tip', (evt) => {
    if (evt.handled) {
      return
    }

    evt.toolTip = createTooltipContent(evt.item!)
    evt.handled = true
  })
}
```

## Example 2: HTML Tooltip Content

```typescript
import { IModelItem, INode, IEdge, IPort, ILabel } from '@yfiles/yfiles'

function createTooltipContent(item: IModelItem): HTMLElement {
  const title = document.createElement('h4')

  // Different title based on item type
  if (item instanceof INode) {
    title.innerHTML = 'Node Tooltip'
  } else if (item instanceof IEdge) {
    title.innerHTML = 'Edge Tooltip'
  } else if (item instanceof IPort) {
    title.innerHTML = 'Port Tooltip'
  } else if (item instanceof ILabel) {
    title.innerHTML = 'Label Tooltip'
  }

  // Extract label text
  let label = ''
  if (item instanceof INode || item instanceof IEdge || item instanceof IPort) {
    if (item.labels.size > 0) {
      label = item.labels.first()!.text
    }
  } else if (item instanceof ILabel) {
    label = item.text
  }

  const text = document.createElement('p')
  text.innerHTML = `Label: ${label}`

  // Build tooltip container
  const tooltip = document.createElement('div')
  tooltip.classList.add('tooltip')
  tooltip.appendChild(title)
  tooltip.appendChild(text)
  return tooltip
}
```

## Example 3: Simple String Tooltip

```typescript
inputMode.addEventListener('query-item-tool-tip', (evt) => {
  if (evt.item instanceof INode) {
    evt.toolTip = `Node: ${evt.item.labels.first()?.text ?? 'No label'}`
    evt.handled = true
  }
})
```

## Example 4: Context Menu with Selection

```typescript
import { GraphEditorInputMode, type PopulateItemContextMenuEventArgs } from '@yfiles/yfiles'

const inputMode = new GraphEditorInputMode()

inputMode.addEventListener(
  'populate-item-context-menu',
  (evt: PopulateItemContextMenuEventArgs<IModelItem>) => {
    if (evt.handled) {
      return
    }

    // Different menu based on selection
    if (graphComponent.selection.nodes.size > 0) {
      evt.contextMenu = [
        {
          label: 'Cut',
          action: () => inputMode.cut()
        },
        {
          label: 'Copy',
          action: () => inputMode.copy()
        },
        {
          label: 'Delete',
          action: () => inputMode.deleteSelection()
        }
      ]
    } else {
      // No node selected
      evt.contextMenu = [
        {
          label: 'Select all',
          action: () => inputMode.selectAll()
        },
        {
          label: 'Paste',
          action: () => inputMode.pasteAtLocation(evt.queryLocation),
          disabled: graphComponent.clipboard.isEmpty
        }
      ]
    }
  }
)
```

## Example 5: Context Menu with Icons

```typescript
evt.contextMenu = [
  {
    label: 'Cut',
    action: () => inputMode.cut(),
    icon: `url("./icons/cut.svg")`
  },
  {
    label: 'Copy',
    action: () => inputMode.copy(),
    icon: `url("./icons/copy.svg")`
  },
  {
    label: 'Delete',
    action: () => inputMode.deleteSelection(),
    icon: `url("./icons/delete.svg")`
  }
]
```

## Example 6: Graph Overview Component

```typescript
import { GraphComponent, GraphOverviewComponent } from '@yfiles/yfiles'

// Create main graph component
const graphComponent = new GraphComponent('#graphComponent')

// Create overview component linked to main component
const overviewComponent = new GraphOverviewComponent('overviewComponent', graphComponent)

// Optional: Toggle visibility
const overviewContainer = overviewComponent.htmlElement.parentElement!
const overviewHeader = overviewContainer.querySelector('.demo-overlay__header')!
overviewHeader.addEventListener('click', () => {
  overviewContainer.classList.toggle('collapsed')
})
```

## Example 7: Graph Search with Highlighting

```typescript
import { GraphComponent, NodeStyleIndicatorRenderer, ShapeNodeStyle } from '@yfiles/yfiles'

// Configure highlight style
function initSearchHighlightingStyle(graphComponent: GraphComponent): void {
  const searchHighlightStyle = new NodeStyleIndicatorRenderer({
    nodeStyle: new ShapeNodeStyle({
      shape: 'round-rectangle',
      stroke: '3px #0B7189',
      fill: 'transparent'
    }),
    margins: 7
  })
  graphComponent.graph.decorator.nodes.highlightRenderer.addConstant(searchHighlightStyle)
}

// Update search results
function updateSearch(graphComponent: GraphComponent, searchText: string): void {
  const highlights = graphComponent.highlights

  // Clear previous highlights
  highlights.clear()

  if (searchText.trim() !== '') {
    graphComponent.graph.nodes.forEach((node) => {
      if (matches(node, searchText)) {
        highlights.add(node)
      }
    })
  }
}

// Match function
function matches(node: INode, text: string): boolean {
  return node.labels.some((label) =>
    label.text.toLowerCase().includes(text.toLowerCase())
  )
}
```

## Example 8: Search with Input Field

```typescript
// Wire up search box
document
  .querySelector<HTMLInputElement>('#searchBox')!
  .addEventListener('input', (e: any) => {
    updateSearch(graphComponent, e.target.value)
  })
```

## Example 9: Click Event Handlers

```typescript
import { GraphEditorInputMode } from '@yfiles/yfiles'

const inputMode = new GraphEditorInputMode()

// Single click
inputMode.addEventListener('item-clicked', (evt) => {
  console.log('Item clicked:', evt.item)
  // evt.handled = true // Prevent default behavior
})

// Double click
inputMode.addEventListener('item-double-clicked', (evt) => {
  console.log('Item double-clicked:', evt.item)
  evt.handled = true // Prevent label editing
})

// Right click
inputMode.addEventListener('item-right-clicked', (evt) => {
  console.log('Item right-clicked:', evt.item)
})

// Left click specifically
inputMode.addEventListener('item-left-clicked', (evt) => {
  if (evt.item instanceof INode) {
    console.log('Node left-clicked:', evt.item)
  }
})
```

## Example 10: Click with Modifier Keys

```typescript
import { ModifierKeys } from '@yfiles/yfiles'

inputMode.addEventListener('item-left-clicked', (evt) => {
  if (evt.modifiers === ModifierKeys.CONTROL) {
    // Ctrl+Click behavior
    console.log('Ctrl+Click on', evt.item)
    evt.handled = true
  } else if (evt.modifiers === ModifierKeys.SHIFT) {
    // Shift+Click behavior
    console.log('Shift+Click on', evt.item)
  }
})
```

## Example 11: Selection Changed Events

```typescript
// Item added to selection
graphComponent.selection.addEventListener('item-added', (evt) => {
  console.log('Selected:', evt.item)
  updateDetailsPanel(evt.item)
})

// Item removed from selection
graphComponent.selection.addEventListener('item-removed', (evt) => {
  console.log('Deselected:', evt.item)
})

// Current item changed (focused item)
graphComponent.addEventListener('current-item-changed', (evt) => {
  const currentItem = graphComponent.currentItem
  if (currentItem) {
    console.log('Current item:', currentItem)
    updateDetailsPanel(currentItem)
  }
})
```

## Example 12: Details Panel on Selection

```typescript
function updateDetailsPanel(item: IModelItem | null): void {
  const detailsPanel = document.querySelector('#details-panel')!

  if (!item) {
    detailsPanel.innerHTML = '<p>No selection</p>'
    return
  }

  if (item instanceof INode) {
    const label = item.labels.first()?.text ?? 'No label'
    detailsPanel.innerHTML = `
      <h3>Node Details</h3>
      <p><strong>Label:</strong> ${label}</p>
      <p><strong>Position:</strong> ${item.layout.x}, ${item.layout.y}</p>
      <p><strong>Size:</strong> ${item.layout.width} × ${item.layout.height}</p>
    `
  } else if (item instanceof IEdge) {
    const label = item.labels.first()?.text ?? 'No label'
    detailsPanel.innerHTML = `
      <h3>Edge Details</h3>
      <p><strong>Label:</strong> ${label}</p>
      <p><strong>Source:</strong> ${item.sourceNode?.labels.first()?.text}</p>
      <p><strong>Target:</strong> ${item.targetNode?.labels.first()?.text}</p>
    `
  }
}

// Wire up to selection
graphComponent.selection.addEventListener('item-added', (evt) => {
  if (graphComponent.selection.size === 1) {
    updateDetailsPanel(evt.item)
  }
})

graphComponent.selection.addEventListener('item-removed', () => {
  if (graphComponent.selection.size === 0) {
    updateDetailsPanel(null)
  }
})
```

## Example 13: Hover Effects

```typescript
import { GraphEditorInputMode, GraphItemTypes } from '@yfiles/yfiles'

const inputMode = new GraphEditorInputMode()

// Enable hover input mode
inputMode.itemHoverInputMode.enabled = true
inputMode.itemHoverInputMode.hoverItems = GraphItemTypes.NODE | GraphItemTypes.EDGE

// React to hover
inputMode.itemHoverInputMode.addEventListener('hovered-item-changed', (evt) => {
  const highlights = graphComponent.highlights
  highlights.clear()

  const item = evt.item
  if (item) {
    highlights.add(item)

    // Highlight related items
    if (item instanceof INode) {
      graphComponent.graph.edgesAt(item).forEach(edge => {
        highlights.add(edge)
      })
    }
  }
})
```

## Example 14: Canvas Click (Empty Area)

```typescript
inputMode.addEventListener('canvas-clicked', (evt) => {
  console.log('Canvas clicked at:', evt.location)

  // Clear selection on empty area click
  graphComponent.selection.clear()

  evt.handled = true // Prevent default node creation
})
```

## Example 15: Multi-Selection Finished

```typescript
inputMode.addEventListener('multi-selection-finished', (evt) => {
  console.log('Selection finished. Selected items:')
  evt.selection.forEach(item => {
    console.log('  -', item)
  })
})
```

## Common Patterns

### Pattern 1: Tooltip with Data from node.tag

```typescript
inputMode.addEventListener('query-item-tool-tip', (evt) => {
  if (evt.item instanceof INode && evt.item.tag) {
    const data = evt.item.tag
    evt.toolTip = `
      <div class="tooltip">
        <h4>${data.name}</h4>
        <p>${data.description}</p>
      </div>
    `
    evt.handled = true
  }
})
```

### Pattern 2: Context Menu Based on Item Type

```typescript
inputMode.addEventListener('populate-item-context-menu', (evt) => {
  if (evt.item instanceof INode) {
    evt.contextMenu = [
      { label: 'Edit Node', action: () => editNode(evt.item) },
      { label: 'Delete Node', action: () => graph.remove(evt.item) }
    ]
  } else if (evt.item instanceof IEdge) {
    evt.contextMenu = [
      { label: 'Reverse Edge', action: () => inputMode.reverseEdge(evt.item) },
      { label: 'Delete Edge', action: () => graph.remove(evt.item) }
    ]
  }
})
```

### Pattern 3: Search with Custom Matching

```typescript
function matches(node: INode, query: string): boolean {
  const lowerQuery = query.toLowerCase()

  // Match label
  if (node.labels.some(l => l.text.toLowerCase().includes(lowerQuery))) {
    return true
  }

  // Match tag data
  if (node.tag) {
    const data = node.tag
    return Object.values(data).some(value =>
      String(value).toLowerCase().includes(lowerQuery)
    )
  }

  return false
}
```

### Pattern 4: Synchronized Selection and Details

```typescript
// Keep details panel synced with selection
function setupDetailsSync(graphComponent: GraphComponent): void {
  graphComponent.addEventListener('current-item-changed', () => {
    updateDetailsPanel(graphComponent.currentItem)
  })

  graphComponent.selection.addEventListener('item-added', () => {
    if (graphComponent.selection.size === 1) {
      graphComponent.currentItem = graphComponent.selection.first()
    }
  })
}
```

### Pattern 5: Clear Highlights on Click

```typescript
// Clear search highlights when clicking items
inputMode.addEventListener('item-clicked', () => {
  graphComponent.highlights.clear()
})
```
