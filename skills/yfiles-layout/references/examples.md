# Layout - Complete Examples

## Example 1: Apply Hierarchical Layout

```typescript
import { HierarchicalLayout, LayoutExecutor, GraphComponent } from '@yfiles/yfiles'

async function applyHierarchicalLayout(graphComponent: GraphComponent) {
  const layout = new HierarchicalLayout({
    layoutOrientation: 'top-to-bottom',
    minimumLayerDistance: 50,
    nodeToNodeDistance: 30
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    animationDuration: '0.5s',
    animateViewport: true
  }).start()
}
```

## Example 2: Organic Layout with Custom Settings

```typescript
import { OrganicLayout, LayoutExecutor } from '@yfiles/yfiles'

async function applySocialNetworkLayout(graphComponent: GraphComponent) {
  const layout = new OrganicLayout({
    minimumNodeDistance: 50,
    preferredEdgeLength: 100,
    scope: 'all',
    deterministic: true,
    considerNodeSizes: true
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    animationDuration: '1s',
    easedAnimation: true
  }).start()
}
```

## Example 3: Tree Layout for File System

```typescript
import { TreeLayout, TreeLayoutEdgeRoutingStyle, LayoutExecutor } from '@yfiles/yfiles'

async function applyFileTreeLayout(graphComponent: GraphComponent) {
  const layout = new TreeLayout({
    layoutOrientation: 'top-to-bottom',
    defaultNodeDistance: 40,
    defaultLayerDistance: 60,
    edgeRoutingStyle: TreeLayoutEdgeRoutingStyle.ORTHOGONAL
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    animationDuration: '0.7s',
    animateViewport: true
  }).start()
}
```

## Example 4: Layout After GraphBuilder

```typescript
import { GraphBuilder, HierarchicalLayout, LayoutExecutor } from '@yfiles/yfiles'

async function buildAndLayoutGraph(
  graphComponent: GraphComponent,
  nodesData: any[],
  edgesData: any[]
) {
  // Build graph from data
  const builder = new GraphBuilder(graphComponent.graph)
  builder.createNodesSource({ data: nodesData, id: 'id', labels: ['name'] })
  builder.createEdgesSource({
    data: edgesData,
    id: 'id',
    sourceId: 'source',
    targetId: 'target'
  })
  builder.buildGraph()

  // Apply layout
  await new LayoutExecutor({
    graphComponent,
    layout: new HierarchicalLayout(),
    animationDuration: '0.5s'
  }).start()
}
```

## Example 5: Incremental Layout for New Nodes

```typescript
import { HierarchicalLayout, HierarchicalLayoutData, LayoutExecutor } from '@yfiles/yfiles'

async function addNodeAndLayout(
  graphComponent: GraphComponent,
  newNodeData: any
) {
  const graph = graphComponent.graph

  // Create new node
  const newNode = graph.createNode()
  newNode.tag = { ...newNodeData, isNew: true }

  // Apply incremental layout
  const layout = new HierarchicalLayout({
    fromSketchMode: true
  })

  const layoutData = new HierarchicalLayoutData()
  layoutData.incrementalHints.contextDelegate = (item) => {
    return item.tag?.isNew ? 'incremental-item' : null
  }

  await new LayoutExecutor({
    graphComponent,
    layout,
    layoutData,
    animationDuration: '0.3s'
  }).start()

  // Clear isNew flag
  newNode.tag.isNew = false
}
```

## Example 6: Partial Layout (Only Some Nodes)

```typescript
import { PartialLayout, PartialLayoutData, HierarchicalLayout, LayoutExecutor } from '@yfiles/yfiles'

async function layoutSubset(graphComponent: GraphComponent, nodesToLayout: INode[]) {
  const layout = new PartialLayout({
    coreLayout: new HierarchicalLayout(),
    layoutOrientation: 'top-to-bottom'
  })

  const nodeSet = new Set(nodesToLayout)
  const layoutData = new PartialLayoutData({
    affectedNodes: (node) => nodeSet.has(node)
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    layoutData,
    animationDuration: '0.5s'
  }).start()
}
```

## Example 7: Sequential Layout (Multiple Algorithms)

```typescript
import {
  SequentialLayout,
  ComponentLayout,
  HierarchicalLayout,
  EdgeRouter,
  LayoutExecutor
} from '@yfiles/yfiles'

async function applyCompoundLayout(graphComponent: GraphComponent) {
  const layout = new SequentialLayout({
    layouts: [
      new ComponentLayout(),        // Arrange components
      new HierarchicalLayout(),     // Layout each component
      new EdgeRouter()              // Route edges nicely
    ]
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    animationDuration: '1s'
  }).start()
}
```

## Example 8: Layout with Fixed Nodes

```typescript
import { HierarchicalLayout, HierarchicalLayoutData, LayoutExecutor } from '@yfiles/yfiles'

async function layoutWithFixedNodes(
  graphComponent: GraphComponent,
  fixedNodes: INode[]
) {
  const layout = new HierarchicalLayout()

  const fixedNodeSet = new Set(fixedNodes)
  const layoutData = new HierarchicalLayoutData()

  layoutData.nodeLayoutDescriptors.delegate = (node) => {
    if (fixedNodeSet.has(node)) {
      return { layerConstraint: 'fixed' }
    }
    return null
  }

  await new LayoutExecutor({
    graphComponent,
    layout,
    layoutData,
    animationDuration: '0.5s'
  }).start()
}
```

## Example 9: Layout Different Node Types Differently

```typescript
import { HierarchicalLayout, HierarchicalLayoutData, LayoutExecutor } from '@yfiles/yfiles'

async function layoutByType(graphComponent: GraphComponent) {
  const layout = new HierarchicalLayout()
  const layoutData = new HierarchicalLayoutData()

  // Assign different spacing for different types
  layoutData.nodeTypes.delegate = (node) => {
    return node.tag?.type || 'default'
  }

  layoutData.nodeLayoutDescriptors.delegate = (node) => {
    if (node.tag?.type === 'important') {
      return {
        minimumSize: new Size(100, 60),
        layerAlignment: 0.5  // Center in layer
      }
    }
    return null
  }

  await new LayoutExecutor({
    graphComponent,
    layout,
    layoutData,
    animationDuration: '0.5s'
  }).start()
}
```

## Example 10: Circular Layout for Cycle Detection

```typescript
import { CircularLayout, LayoutExecutor } from '@yfiles/yfiles'

async function highlightCycles(graphComponent: GraphComponent) {
  const layout = new CircularLayout({
    singleCycleLayout: true,
    balloonLayout: false
  })

  await new LayoutExecutor({
    graphComponent,
    layout,
    animationDuration: '0.7s',
    animateViewport: true
  }).start()
}
```

## Example 11: Layout Without Animation

```typescript
import { HierarchicalLayout, LayoutExecutor } from '@yfiles/yfiles'

async function layoutInstantly(graphComponent: GraphComponent) {
  await new LayoutExecutor({
    graphComponent,
    layout: new HierarchicalLayout(),
    animationDuration: '0s'  // No animation
  }).start()

  graphComponent.fitGraphBounds()
}
```

## Example 12: Layout with Custom Animation Duration

```typescript
import { OrganicLayout, LayoutExecutor, TimeSpan } from '@yfiles/yfiles'

async function layoutWithSlowAnimation(graphComponent: GraphComponent) {
  await new LayoutExecutor({
    graphComponent,
    layout: new OrganicLayout(),
    animationDuration: TimeSpan.fromSeconds(2),  // 2 second animation
    easedAnimation: true,
    animateViewport: true
  }).start()
}
```
