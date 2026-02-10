# Quick Reference - yFiles for HTML Claude Plugin

Quick reference for all skills in the yFiles for HTML Claude Plugin.

## Installation

```bash
/plugin install yfiles@github@yworks/yfiles-for-html-claude-plugin
```

## Skills Overview

| Skill | Command | Use When |
|-------|---------|----------|
| **yfiles-init** | `/yfiles:init` | Initialize new yFiles for HTML app |
| **yfiles-graphbuilder** | `/yfiles:graphbuilder` | Load data into graph |
| **yfiles-layout** | `/yfiles:layout` | Arrange nodes automatically |
| **yfiles-nodestyle-basic** | `/yfiles:nodestyle-basic` | Create custom node visuals |
| **yfiles-nodestyle-configure** | `/yfiles:nodestyle-configure` | Make styles data-driven |
| **yfiles-nodestyle-interaction** | `/yfiles:nodestyle-interaction` | Add hit testing |
| **yfiles-nodestyle-advanced** | `/yfiles:nodestyle-advanced` | Optimize rendering |
| **yfiles-interactivity** | `/yfiles:interactivity` | Add tooltips, menus, search |

## Common Tasks

### Initialize Application
```typescript
// Auto-triggered by: "create yFiles app", "initialize yFiles"
import { GraphComponent, License } from '@yfiles/yfiles'
import licenseData from './license.json'

License.value = licenseData
const graphComponent = new GraphComponent('#graphComponent')
```

### Load Data
```typescript
// Auto-triggered by: "load JSON", "build graph from data"
const builder = new GraphBuilder(graph)
builder.createNodesSource({ data: nodes, id: 'id' })
builder.createEdgesSource({ data: edges, sourceId: 'source', targetId: 'target' })
builder.buildGraph()
```

### Apply Layout
```typescript
// Auto-triggered by: "apply layout", "arrange hierarchically"
await new LayoutExecutor({
  graphComponent,
  layout: new HierarchicalLayout()
}).start()
```

### Custom Node Style
```typescript
// Auto-triggered by: "custom node style", "customize nodes"
export class MyNodeStyle extends NodeStyleBase {
  protected createVisual(context, node) {
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.width.baseVal.value = node.layout.width
    rect.height.baseVal.value = node.layout.height
    rect.setAttribute('fill', '#0b7189')
    SvgVisual.setTranslate(rect, node.layout.x, node.layout.y)
    return SvgVisual.from(rect)
  }
}
```

### Add Tooltips
```typescript
// Auto-triggered by: "add tooltips", "show node info on hover"
inputMode.addEventListener('query-item-tool-tip', (evt) => {
  if (evt.item instanceof INode) {
    evt.toolTip = `Node: ${evt.item.labels.first()?.text}`
    evt.handled = true
  }
})
```

### Context Menu
```typescript
// Auto-triggered by: "add context menu", "right-click menu"
inputMode.addEventListener('populate-item-context-menu', (evt) => {
  evt.contextMenu = [
    { label: 'Delete', action: () => graph.remove(evt.item) }
  ]
})
```

### Graph Search
```typescript
// Auto-triggered by: "add search", "find nodes"
function updateSearch(query) {
  graphComponent.highlights.clear()
  graph.nodes.forEach(node => {
    if (node.labels.some(l => l.text.includes(query))) {
      graphComponent.highlights.add(node)
    }
  })
}
```

## Trigger Keywords

Skills are automatically activated when you mention:

- **init**: "initialize", "create app", "new demo", "setup yfiles"
- **graphbuilder**: "load data", "import JSON", "build graph", "GraphBuilder"
- **layout**: "layout", "arrange", "hierarchical", "organic", "tree"
- **nodestyle-basic**: "custom node style", "NodeStyleBase", "createVisual"
- **nodestyle-configure**: "configurable style", "node.tag", "data binding"
- **nodestyle-interaction**: "isHit", "hit testing", "getOutline", "edge cropping"
- **nodestyle-advanced**: "isVisible", "getBounds", "group node", "viewport culling"
- **interactivity**: "tooltip", "context menu", "search", "overview", "click handler"

## MCP Integration

All skills work with yFiles MCP server, but you need to make sure that you are logged in into the yfiles-dev-suite:

```json
{
  "mcpServers": {
    "yfiles": {
      "command": "npx",
      "args": ["-y", "yfiles-dev-suite@latest", "--mcp"]
    }
  }
}
```

Skills will query MCP for:
- Current API documentation
- Symbol details and examples
- Best practices

## File Locations

### Skill Files
- **Main**: `skills/[skill-name]/SKILL.md`
- **Examples**: `skills/[skill-name]/examples.md`
- **Reference**: `skills/[skill-name]/reference.md`

### Documentation
- **README**: Overview and installation
- **CHANGELOG**: Version history
- **CONTRIBUTING**: Development guidelines
- **SETUP**: GitHub hosting guide

## Version Info

**Current Version**: 1.0.0
**yFiles Version**: 3.0+
**License**: MIT

## Resources

- [yFiles Docs](https://docs.yfiles.com/yfileshtml/)
- [yFiles MCP](https://www.yfiles.com/the-yfiles-sdk/web/yfiles-for-html/yfiles-mcp-server)
- [Claude Code Docs](https://code.claude.com/docs)
- [Plugin GitHub](https://github.com/yworks/yfiles-for-html-claude-plugin)

## Support

- **Plugin Issues**: [GitHub Issues](https://github.com/yworks/yfiles-for-html-claude-plugin/issues)
- **yFiles Support**: support@yworks.com
- **Claude Code**: code.claude.com/docs

---

**Pro Tip**: Let Claude auto-activate skills by describing what you want in natural language. Explicit invocation with `/yfiles:skill-name` is optional.
