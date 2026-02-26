# GraphBuilder - Common Patterns

## Basic Graph Creation

```typescript
import { GraphBuilder } from '@yfiles/yfiles'

function buildGraph(graphComponent, nodesData, edgesData) {
  const graph = graphComponent.graph
  graph.clear()

  const builder = new GraphBuilder(graph)

  builder.createNodesSource({ data: nodesData, id: 'id' })
  builder.createEdgesSource({
    data: edgesData,
    id: 'id',
    sourceId: 'source',
    targetId: 'target'
  })

  builder.buildGraph()
  graphComponent.fitGraphBounds()
}
```

## Custom Styles from Data

```typescript
import { ShapeNodeStyle } from '@yfiles/yfiles'

const nodesSource = builder.createNodesSource({ data: nodesData, id: 'id' })

nodesSource.nodeCreator.styleProvider = (dataItem) => {
  return new ShapeNodeStyle({
    fill: dataItem.color || '#0b7189',
    shape: dataItem.shape || 'round-rectangle'
  })
}
```

## Labels from Data

### Simple label (single field)
```typescript
builder.createNodesSource({
  data: nodesData,
  id: 'id',
  labels: ['name']  // Field name
})
```

### Computed label (function)
```typescript
builder.createNodesSource({
  data: nodesData,
  id: 'id',
  labels: [(item) => `${item.firstName} ${item.lastName}`]
})
```

### Multiple labels
```typescript
builder.createNodesSource({
  data: nodesData,
  id: 'id',
  labels: ['name', (item) => item.title]
})
```

## Node Positioning

```typescript
import { Rect } from '@yfiles/yfiles'

builder.createNodesSource({
  data: nodesData,
  id: 'id',
  layout: (item) => new Rect(item.x, item.y, item.width || 60, item.height || 40)
})
```

## Updating Existing Graph

```typescript
// First build
builder.buildGraph()

// Later, when data changes
builder.updateGraph()  // Updates instead of rebuilding
```

## Loading from JSON

```typescript
async function loadFromJSON(graphComponent, url) {
  const response = await fetch(url)
  const data = await response.json()

  const builder = new GraphBuilder(graphComponent.graph)
  builder.createNodesSource({ data: data.nodes, id: 'id' })
  builder.createEdgesSource({
    data: data.edges,
    id: 'id',
    sourceId: 'source',
    targetId: 'target'
  })
  builder.buildGraph()

  graphComponent.fitGraphBounds()
}
```

## Edge Styles from Data

```typescript
import { PolylineEdgeStyle, Arrow, ArrowType } from '@yfiles/yfiles'

const edgesSource = builder.createEdgesSource({
  data: edgesData,
  id: 'id',
  sourceId: 'source',
  targetId: 'target'
})

edgesSource.edgeCreator.styleProvider = (dataItem) => {
  return new PolylineEdgeStyle({
    stroke: `${dataItem.thickness || 2}px ${dataItem.color || '#662b00'}`,
    targetArrow: new Arrow({
      type: ArrowType.TRIANGLE,
      fill: dataItem.color || '#662b00'
    })
  })
}
```

## Using ID Provider Functions

```typescript
builder.createNodesSource({
  data: nodesData,
  id: (item) => item.customId  // Function instead of field name
})

builder.createEdgesSource({
  data: edgesData,
  id: (item) => item.edgeId,
  sourceId: (item) => item.from,
  targetId: (item) => item.to
})
```

## Default Styles (Applied to All)

```typescript
const nodesSource = builder.createNodesSource({
  data: nodesData,
  id: 'id'
})

// Set default style
nodesSource.nodeCreator.defaults.style = new ShapeNodeStyle({
  fill: '#0b7189',
  shape: 'round-rectangle'
})
```

## Conditional Styling

```typescript
nodesSource.nodeCreator.styleProvider = (item) => {
  if (item.type === 'important') {
    return new ShapeNodeStyle({ fill: '#ff0000', shape: 'ellipse' })
  } else if (item.type === 'normal') {
    return new ShapeNodeStyle({ fill: '#0b7189', shape: 'rectangle' })
  }
  return undefined  // Use default
}
```

## Data Binding via Tags

```typescript
// After building, access original data
graph.nodes.forEach(node => {
  const data = node.tag  // Original data item
  console.log(data.customField)
})

// Use in event handlers
graphComponent.addItemClickedListener((sender, args) => {
  if (args.item instanceof INode) {
    const data = args.item.tag
    console.log('Clicked:', data.name)
  }
})
```
