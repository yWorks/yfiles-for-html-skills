# GraphBuilder - Complete Examples

## Example 1: Simple Social Network

```typescript
import { GraphBuilder, GraphComponent, ShapeNodeStyle } from '@yfiles/yfiles'

const personData = [
  { id: '1', name: 'Alice', age: 30 },
  { id: '2', name: 'Bob', age: 25 },
  { id: '3', name: 'Charlie', age: 35 }
]

const friendshipData = [
  { id: 'e1', from: '1', to: '2', since: 2020 },
  { id: 'e2', from: '2', to: '3', since: 2021 },
  { id: 'e3', from: '1', to: '3', since: 2019 }
]

function buildSocialNetwork(graphComponent: GraphComponent) {
  const graph = graphComponent.graph
  graph.clear()

  const builder = new GraphBuilder(graph)

  const nodesSource = builder.createNodesSource({
    data: personData,
    id: 'id',
    labels: [(item) => `${item.name}\n(${item.age})`]
  })

  nodesSource.nodeCreator.styleProvider = (item) => {
    return new ShapeNodeStyle({
      fill: item.age > 30 ? '#4a90e2' : '#7ed321',
      shape: 'ellipse'
    })
  }

  builder.createEdgesSource({
    data: friendshipData,
    id: 'id',
    sourceId: 'from',
    targetId: 'to'
  })

  builder.buildGraph()
  graphComponent.fitGraphBounds()
}
```

## Example 2: Organization Chart with Groups

```typescript
import { GraphBuilder, Rect } from '@yfiles/yfiles'

const departments = [
  { id: 'eng', name: 'Engineering', x: 0, y: 0, width: 400, height: 300 },
  { id: 'sales', name: 'Sales', x: 450, y: 0, width: 400, height: 300 }
]

const employees = [
  { id: 'e1', name: 'Alice', dept: 'eng', role: 'Engineer' },
  { id: 'e2', name: 'Bob', dept: 'eng', role: 'Manager' },
  { id: 'e3', name: 'Charlie', dept: 'sales', role: 'Sales Rep' },
  { id: 'e4', name: 'Diana', dept: 'sales', role: 'Sales Manager' }
]

const reporting = [
  { id: 'r1', from: 'e1', to: 'e2' },
  { id: 'r2', from: 'e3', to: 'e4' }
]

function buildOrgChart(graphComponent: GraphComponent) {
  const builder = new GraphBuilder(graphComponent.graph)

  // Create departments as group nodes
  builder.createGroupNodesSource({
    data: departments,
    id: 'id',
    labels: ['name'],
    layout: (item) => new Rect(item.x, item.y, item.width, item.height)
  })

  // Create employees inside departments
  builder.createNodesSource({
    data: employees,
    id: 'id',
    parentId: 'dept',
    labels: [(item) => `${item.name}\n${item.role}`]
  })

  builder.createEdgesSource({
    data: reporting,
    id: 'id',
    sourceId: 'from',
    targetId: 'to'
  })

  builder.buildGraph()
  graphComponent.fitGraphBounds()
}
```

## Example 3: Loading from REST API

```typescript
async function loadGraphFromAPI(graphComponent: GraphComponent, apiUrl: string) {
  try {
    const response = await fetch(apiUrl)
    const data = await response.json()

    const graph = graphComponent.graph
    graph.clear()

    const builder = new GraphBuilder(graph)

    builder.createNodesSource({
      data: data.nodes,
      id: 'id',
      labels: ['name']
    })

    builder.createEdgesSource({
      data: data.edges,
      id: 'id',
      sourceId: 'source',
      targetId: 'target'
    })

    builder.buildGraph()

    // Apply layout
    const { HierarchicalLayout, LayoutExecutor } = await import('@yfiles/yfiles')
    await new LayoutExecutor({
      graphComponent,
      layout: new HierarchicalLayout(),
      animationDuration: '0.5s'
    }).start()

  } catch (error) {
    console.error('Failed to load graph:', error)
  }
}
```

## Example 4: Tree with TreeBuilder

```typescript
import { TreeBuilder, TreeLayout, LayoutExecutor } from '@yfiles/yfiles'

const fileSystemData = {
  name: 'root',
  children: [
    {
      name: 'src',
      children: [
        { name: 'index.ts' },
        { name: 'app.ts' }
      ]
    },
    {
      name: 'tests',
      children: [
        { name: 'app.test.ts' }
      ]
    },
    { name: 'package.json' }
  ]
}

async function buildFileTree(graphComponent: GraphComponent) {
  const graph = graphComponent.graph
  graph.clear()

  const builder = new TreeBuilder(graph)

  const nodesSource = builder.createRootNodesSource({
    data: [fileSystemData],
    id: (item) => item.name,
    childrenBinding: 'children'
  })

  nodesSource.nodeCreator.defaults.labels.textProvider = (item) => item.name

  builder.buildGraph()

  // Apply tree layout
  await new LayoutExecutor({
    graphComponent,
    layout: new TreeLayout(),
    animationDuration: '0.5s'
  }).start()
}
```

## Example 5: Dynamic Updates

```typescript
import { GraphBuilder, GraphComponent } from '@yfiles/yfiles'

class DynamicGraphBuilder {
  private builder: GraphBuilder
  private nodesData: any[] = []
  private edgesData: any[] = []

  constructor(private graphComponent: GraphComponent) {
    const graph = graphComponent.graph
    this.builder = new GraphBuilder(graph)

    this.builder.createNodesSource({ data: this.nodesData, id: 'id', labels: ['name'] })
    this.builder.createEdgesSource({
      data: this.edgesData,
      id: 'id',
      sourceId: 'source',
      targetId: 'target'
    })

    this.builder.buildGraph()
  }

  addNode(id: string, name: string) {
    this.nodesData.push({ id, name })
    this.builder.updateGraph()
    this.graphComponent.fitGraphBounds()
  }

  addEdge(id: string, source: string, target: string) {
    this.edgesData.push({ id, source, target })
    this.builder.updateGraph()
  }

  removeNode(id: string) {
    const index = this.nodesData.findIndex(n => n.id === id)
    if (index !== -1) {
      this.nodesData.splice(index, 1)
      this.builder.updateGraph()
    }
  }
}

// Usage
const dynamicBuilder = new DynamicGraphBuilder(graphComponent)
dynamicBuilder.addNode('1', 'Node 1')
dynamicBuilder.addNode('2', 'Node 2')
dynamicBuilder.addEdge('e1', '1', '2')
```

## Example 6: Styled by Data Type

```typescript
import { GraphBuilder, ShapeNodeStyle, PolylineEdgeStyle } from '@yfiles/yfiles'

const mixedData = [
  { id: '1', type: 'person', name: 'Alice' },
  { id: '2', type: 'company', name: 'Acme Corp' },
  { id: '3', type: 'person', name: 'Bob' }
]

const relationships = [
  { id: 'e1', source: '1', target: '2', type: 'works-for' },
  { id: 'e2', source: '3', target: '2', type: 'works-for' }
]

function buildTypedGraph(graphComponent: GraphComponent) {
  const builder = new GraphBuilder(graphComponent.graph)

  const nodesSource = builder.createNodesSource({
    data: mixedData,
    id: 'id',
    labels: ['name']
  })

  nodesSource.nodeCreator.styleProvider = (item) => {
    if (item.type === 'person') {
      return new ShapeNodeStyle({
        fill: '#4a90e2',
        shape: 'ellipse'
      })
    } else if (item.type === 'company') {
      return new ShapeNodeStyle({
        fill: '#f5a623',
        shape: 'rectangle'
      })
    }
    return undefined
  }

  const edgesSource = builder.createEdgesSource({
    data: relationships,
    id: 'id',
    sourceId: 'source',
    targetId: 'target'
  })

  edgesSource.edgeCreator.styleProvider = (item) => {
    return new PolylineEdgeStyle({
      stroke: item.type === 'works-for' ? '2px #4a90e2' : '2px #999'
    })
  }

  builder.buildGraph()
  graphComponent.fitGraphBounds()
}
```
