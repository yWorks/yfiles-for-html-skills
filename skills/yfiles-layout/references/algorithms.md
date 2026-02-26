# Layout Algorithms Reference

## HierarchicalLayout

**Best for**: Flowcharts, org charts, dependency graphs, directed networks

```typescript
import { HierarchicalLayout, LayoutExecutor } from '@yfiles/yfiles'

const layout = new HierarchicalLayout({
  layoutOrientation: 'top-to-bottom',  // 'left-to-right', 'bottom-to-top', 'right-to-left'
  minimumLayerDistance: 50,
  nodeToNodeDistance: 30,
  edgeToEdgeDistance: 15
})

await new LayoutExecutor({
  graphComponent,
  layout,
  animationDuration: '0.5s'
}).start()
```

**Key options:**
- `layoutOrientation`: Direction of flow
- `minimumLayerDistance`: Space between layers
- `nodeToNodeDistance`: Space between nodes in same layer
- `fromSketchMode`: Respect current positions (incremental)

## OrganicLayout

**Best for**: Social networks, general undirected graphs, clustering

```typescript
import { OrganicLayout } from '@yfiles/yfiles'

const layout = new OrganicLayout({
  minimumNodeDistance: 40,
  preferredEdgeLength: 80,
  scope: 'all',  // 'mainly-subset', 'subset'
  deterministic: true
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

**Key options:**
- `minimumNodeDistance`: Minimum space between nodes
- `preferredEdgeLength`: Ideal edge length
- `scope`: What to layout (all nodes, subset, etc.)
- `deterministic`: Same input = same output

## TreeLayout

**Best for**: File systems, decision trees, hierarchical data without cycles

```typescript
import { TreeLayout, TreeLayoutEdgeRoutingStyle } from '@yfiles/yfiles'

const layout = new TreeLayout({
  layoutOrientation: 'top-to-bottom',
  defaultNodeDistance: 40,
  defaultLayerDistance: 60,
  edgeRoutingStyle: TreeLayoutEdgeRoutingStyle.ORTHOGONAL
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

**Key options:**
- `layoutOrientation`: Tree direction
- `defaultNodeDistance`: Space between siblings
- `defaultLayerDistance`: Space between levels
- `edgeRoutingStyle`: ORTHOGONAL, POLYLINE, STRAIGHT

## CircularLayout

**Best for**: Cyclic structures, highlighting cycles, network topology

```typescript
import { CircularLayout } from '@yfiles/yfiles'

const layout = new CircularLayout({
  balloonLayout: false,
  singleCycleLayout: true,
  fromSketchMode: false
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

**Key options:**
- `balloonLayout`: Tree-like circular arrangement
- `singleCycleLayout`: Single circle vs multiple circles
- `fromSketchMode`: Respect current positions

## OrthogonalLayout

**Best for**: Technical diagrams, UML, BPMN, circuit diagrams

```typescript
import { OrthogonalLayout } from '@yfiles/yfiles'

const layout = new OrthogonalLayout({
  gridSpacing: 20,
  layoutStyle: 'normal'  // 'uniform', 'box', 'mixed'
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

**Key options:**
- `gridSpacing`: Grid spacing
- `layoutStyle`: Layout style variant
- `optimizePerceivedBends`: Reduce perceived bends

## RadialLayout

**Best for**: Star topologies, center-focused hierarchies

```typescript
import { RadialLayout } from '@yfiles/yfiles'

const layout = new RadialLayout({
  minimumNodeDistance: 40,
  minimumLayerDistance: 60,
  centerNodesPolicy: 'weighted-centrality'
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

**Key options:**
- `minimumNodeDistance`: Space between nodes
- `minimumLayerDistance`: Space between layers
- `centerNodesPolicy`: How to choose center nodes

## EdgeRouter (For Existing Layout)

**Best for**: Routing edges with existing node positions

```typescript
import { EdgeRouter } from '@yfiles/yfiles'

const layout = new EdgeRouter({
  minimumNodeToEdgeDistance: 10,
  scope: 'route-affected-edges'
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

Useful after manually positioning nodes.

## LabelingLayout (Label Placement)

**Best for**: Placing labels after layout

```typescript
import { GenericLabeling } from '@yfiles/yfiles'

const layout = new GenericLabeling({
  removeEdgeOverlaps: true,
  removeNodeOverlaps: true
})

await new LayoutExecutor({ graphComponent, layout }).start()
```

Often combined with other layouts via SequentialLayout.

## Common Configuration Patterns

### With orientation
```typescript
layout.layoutOrientation = 'left-to-right'
```

### With animation
```typescript
await new LayoutExecutor({
  graphComponent,
  layout,
  animationDuration: '1s',  // TimeSpan format
  easedAnimation: true
}).start()
```

### Without animation
```typescript
await new LayoutExecutor({
  graphComponent,
  layout,
  animationDuration: '0s'
}).start()
```

### Fit viewport after layout
```typescript
await new LayoutExecutor({
  graphComponent,
  layout,
  animateViewport: true  // Adjusts viewport to fit result
}).start()
```
