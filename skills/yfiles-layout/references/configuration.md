# Advanced Layout Configuration

## Using LayoutData (Constraints and Hints)

```typescript
import { HierarchicalLayout, HierarchicalLayoutData } from '@yfiles/yfiles'

const layout = new HierarchicalLayout()
const layoutData = new HierarchicalLayoutData()

// Constrain nodes to specific layers
layoutData.nodeLayoutDescriptors.delegate = (node) => {
  if (node.tag?.layer !== undefined) {
    return { layerConstraint: node.tag.layer }
  }
  return null
}

// Group edges
layoutData.sourceGroupIds.delegate = (edge) => edge.tag?.groupId

await new LayoutExecutor({
  graphComponent,
  layout,
  layoutData
}).start()
```

## Sequential Layouts (Compound)

```typescript
import { SequentialLayout, ComponentLayout, HierarchicalLayout } from '@yfiles/yfiles'

const layout = new SequentialLayout({
  layouts: [
    new ComponentLayout(),     // First: arrange components
    new HierarchicalLayout()   // Then: layout each component
  ]
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

## Partial Layout (Subset of Elements)

```typescript
import { PartialLayout, PartialLayoutData } from '@yfiles/yfiles'

const layout = new PartialLayout({
  coreLayout: new HierarchicalLayout(),
  layoutOrientation: 'top-to-bottom'
})

const layoutData = new PartialLayoutData({
  affectedNodes: (node) => node.tag?.needsLayout === true,
  affectedEdges: (edge) => edge.tag?.needsLayout === true
})

await new LayoutExecutor({
  graphComponent,
  layout,
  layoutData
}).start()
```

## Incremental Layout (New Elements)

```typescript
import { HierarchicalLayout, HierarchicalLayoutData } from '@yfiles/yfiles'

const layout = new HierarchicalLayout({
  fromSketchMode: true  // Respect current positions
})

const layoutData = new HierarchicalLayoutData()

// Mark new elements
layoutData.incrementalHints.contextDelegate = (item) => {
  return item.tag?.isNew ? 'incremental-item' : null
}

await new LayoutExecutor({
  graphComponent,
  layout,
  layoutData
}).start()
```

## Fixed Nodes (Don't Move)

```typescript
import { HierarchicalLayoutData } from '@yfiles/yfiles'

const layoutData = new HierarchicalLayoutData()

layoutData.nodeLayoutDescriptors.delegate = (node) => {
  if (node.tag?.fixed) {
    return { layerConstraint: 'fixed' }
  }
  return null
}
```

## Edge Bundling

```typescript
import { HierarchicalLayout } from '@yfiles/yfiles'

const layout = new HierarchicalLayout({
  automaticEdgeGrouping: true
})
```

## Port Constraints

```typescript
import { HierarchicalLayoutData } from '@yfiles/yfiles'

const layoutData = new HierarchicalLayoutData()

layoutData.sourcePortCandidates.delegate = (edge) => {
  // Return allowed port locations for source
  return edge.tag?.sourcePortConstraint
}

layoutData.targetPortCandidates.delegate = (edge) => {
  // Return allowed port locations for target
  return edge.tag?.targetPortConstraint
}
```

## Node Types (Different Spacing)

```typescript
import { HierarchicalLayoutData } from '@yfiles/yfiles'

const layoutData = new HierarchicalLayoutData()

layoutData.nodeTypes.delegate = (node) => {
  return node.tag?.type || 'default'
}
```

## Critical Edges (Higher Priority)

```typescript
import { HierarchicalLayoutData } from '@yfiles/yfiles'

const layoutData = new HierarchicalLayoutData()

layoutData.criticalEdges.delegate = (edge) => {
  return edge.tag?.critical === true
}
```

## Minimum Node Size

```typescript
import { HierarchicalLayoutData } from '@yfiles/yfiles'

const layoutData = new HierarchicalLayoutData()

layoutData.nodeLayoutDescriptors.delegate = (node) => {
  return {
    minimumSize: new Size(60, 40)
  }
}
```

## LayoutExecutor Advanced Options

```typescript
await new LayoutExecutor({
  graphComponent,
  graph,  // Optional: specific IGraph
  layout,
  layoutData,

  // Animation
  animationDuration: '1s',
  animateViewport: true,
  easedAnimation: true,

  // Behavior
  allowUserInteraction: false,
  updateContentBounds: true,
  considerViewportLimiter: true,

  // Table layouts
  configureTableLayout: false,

  // Comparators
  nodeComparator: (a, b) => a.tag?.order - b.tag?.order,
  edgeComparator: null
}).start()
```

## Running Layout Without GraphComponent

```typescript
import { LayoutExecutor, DefaultGraph } from '@yfiles/yfiles'

const graph = new DefaultGraph()
// ... populate graph ...

const executor = new LayoutExecutor({
  graph,
  layout: new HierarchicalLayout()
})

await executor.start()

// Graph now has layout applied
```

## Stopping Layout Mid-Execution

```typescript
const executor = new LayoutExecutor({
  graphComponent,
  layout: new HierarchicalLayout(),
  animationDuration: '2s'
})

const promise = executor.start()

// Later: stop if needed
executor.stop()

try {
  await promise
} catch (e) {
  console.log('Layout was stopped')
}
```

## Layout with Custom Duration Per Element

```typescript
import { IAnimation, Animator } from '@yfiles/yfiles'

// Advanced: use Animator directly for custom animation timing
```

## Combining Layouts

### Layout + Edge Routing
```typescript
import { SequentialLayout, OrganicLayout, EdgeRouter } from '@yfiles/yfiles'

const layout = new SequentialLayout({
  layouts: [
    new OrganicLayout(),
    new EdgeRouter()
  ]
})
```

### Layout + Labeling
```typescript
import { SequentialLayout, HierarchicalLayout, GenericLabeling } from '@yfiles/yfiles'

const layout = new SequentialLayout({
  layouts: [
    new HierarchicalLayout(),
    new GenericLabeling()
  ]
})
```

## Component Layout (Multiple Graphs)

```typescript
import { ComponentLayout } from '@yfiles/yfiles'

const layout = new ComponentLayout({
  componentArrangement: 'rows',  // 'columns', 'packed', 'single-row', 'single-column'
  minimumComponentDistance: 50,
  coreLayout: new HierarchicalLayout()  // Layout for each component
})
```
