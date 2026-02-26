# GraphBuilder - Advanced Features

## Group Nodes (Hierarchical Graphs)

```typescript
import { Rect } from '@yfiles/yfiles'

// Create group nodes first
builder.createGroupNodesSource({
  data: groupData,
  id: 'id',
  parentId: 'parentId',  // For nested groups
  layout: (group) => new Rect(group.x, group.y, group.width, group.height)
})

// Then create regular nodes with parent references
builder.createNodesSource({
  data: nodesData,
  id: 'id',
  parentId: 'groupId'  // References group node ID
})
```

## Nested Groups

```typescript
const groupData = [
  { id: 'g1', x: 0, y: 0, width: 400, height: 300 },
  { id: 'g2', parentId: 'g1', x: 10, y: 10, width: 180, height: 130 },  // Inside g1
  { id: 'g3', parentId: 'g1', x: 210, y: 10, width: 180, height: 130 }  // Inside g1
]

const nodeData = [
  { id: 'n1', groupId: 'g2' },  // Inside g2
  { id: 'n2', groupId: 'g3' }   // Inside g3
]
```

## Ports and Bends

```typescript
import { Point } from '@yfiles/yfiles'

builder.createEdgesSource({
  data: edgesData,
  id: 'id',
  sourceId: 'source',
  targetId: 'target',
  bends: (item) => item.bendPoints?.map(p => new Point(p.x, p.y))
})

// After building, set port locations
builder.buildGraph()

graph.edges.forEach(edge => {
  const data = edge.tag
  if (data.sourcePort) {
    graph.setPortLocation(edge.sourcePort, Point.from(data.sourcePort))
  }
  if (data.targetPort) {
    graph.setPortLocation(edge.targetPort, Point.from(data.targetPort))
  }
})
```

## TreeBuilder (For Tree Structures)

```typescript
import { TreeBuilder } from '@yfiles/yfiles'

const treeData = {
  id: 'root',
  children: [
    { id: 'child1', children: [{ id: 'grandchild1' }] },
    { id: 'child2' }
  ]
}

const builder = new TreeBuilder(graph)
builder.createRootNodesSource({
  data: [treeData],
  id: 'id',
  childrenBinding: 'children'
})
builder.buildGraph()
```

## AdjacencyGraphBuilder (Adjacency Lists)

```typescript
import { AdjacencyGraphBuilder } from '@yfiles/yfiles'

const nodeData = [
  { id: 'a', successors: ['b', 'c'] },
  { id: 'b', successors: ['c'] },
  { id: 'c', successors: [] }
]

const builder = new AdjacencyGraphBuilder(graph)
builder.createNodesSource({
  data: nodeData,
  id: 'id',
  successors: 'successors'  // Field containing array of successor IDs
})
builder.buildGraph()
```

## Custom Node Creators

```typescript
import { BaseClass } from '@yfiles/yfiles'

class CustomNodeCreator extends BaseClass(INodeCreator) {
  createNode(graph, groupNode, parent, dataItem) {
    const node = graph.createNode({
      parent,
      layout: new Rect(dataItem.x, dataItem.y, 60, 40),
      style: new ShapeNodeStyle({ fill: dataItem.color }),
      tag: dataItem
    })

    // Add custom label
    if (dataItem.label) {
      graph.addLabel(node, dataItem.label)
    }

    return node
  }

  updateNode(graph, node, groupNode, parent, dataItem) {
    graph.setNodeLayout(node, new Rect(dataItem.x, dataItem.y, 60, 40))
    node.tag = dataItem
  }
}

nodesSource.nodeCreator = new CustomNodeCreator()
```

## Label Placement and Styling

```typescript
import { DefaultLabelStyle, ExteriorLabelModel } from '@yfiles/yfiles'

builder.createNodesSource({
  data: nodesData,
  id: 'id',
  labels: [{
    defaults: {
      style: new DefaultLabelStyle({
        font: '14px Arial',
        textFill: '#000000'
      }),
      layoutParameter: ExteriorLabelModel.NORTH
    },
    text: (item) => item.name
  }]
})
```

## Multiple Node/Edge Sources

```typescript
// Create different node types from different sources
builder.createNodesSource({
  data: personData,
  id: 'id',
  labels: ['name']
})

builder.createNodesSource({
  data: companyData,
  id: 'id',
  labels: ['companyName']
})

// Edges can connect nodes from different sources
builder.createEdgesSource({
  data: employmentData,
  id: 'id',
  sourceId: 'personId',  // References person node
  targetId: 'companyId'  // References company node
})
```

## Incremental Updates

```typescript
// Initial build
builder.buildGraph()

// Add new data
nodesData.push({ id: 'new1', name: 'New Node' })

// Update graph (only processes changes)
builder.updateGraph()

// Remove data
nodesData.splice(0, 1)
builder.updateGraph()
```

## Style Bindings (Dynamic Updates)

```typescript
import { ShapeNodeStyleRenderer } from '@yfiles/yfiles'

nodesSource.nodeCreator.styleBindings.addBinding('fill', (item) => item.color)
nodesSource.nodeCreator.styleBindings.addBinding('shape', (item) => item.shape)

// When data changes and updateGraph() is called, styles update automatically
```

## Layout Bindings

```typescript
nodesSource.nodeCreator.layoutBindings.addBinding('x', (item) => item.x)
nodesSource.nodeCreator.layoutBindings.addBinding('y', (item) => item.y)
nodesSource.nodeCreator.layoutBindings.addBinding('width', (item) => item.w)
nodesSource.nodeCreator.layoutBindings.addBinding('height', (item) => item.h)

// Updates node positions when data changes
```
