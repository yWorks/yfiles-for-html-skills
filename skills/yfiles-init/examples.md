# yFiles Init - Code Examples

Complete file templates for initializing yFiles applications.

## HTML Template

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$ARGUMENTS</title>
  <style>
    body { margin: 0; padding: 0; font-family: Arial, sans-serif; }
    #graphComponent { width: 100%; height: 100vh; }
  </style>
</head>
<body>
  <div id="graphComponent"></div>
  <script type="module" src="./index.ts"></script>
</body>
</html>
```

## ESLint Configuration (Recommended)

### eslint.config.mjs

```javascript
// eslint.config.mjs
import tseslint from "typescript-eslint";
import yfilesconfigs from "@yfiles/eslint-plugin/configs";

export default tseslint.config(
  // TypeScript rules (type-checked)
  ...tseslint.configs.recommendedTypeChecked,

  // yFiles plugin preset (type-checked)
  yfilesconfigs.recommendedTypeChecked,

  // Configure TypeScript project for typed linting
  {
    languageOptions: {
      parserOptions: {
        project: ["./tsconfig.json"],
        tsconfigRootDir: import.meta.dirname,
      },
    },
  },

  // Optional: customize individual rules
  {
    rules: {
      // Enforce yFiles 3.0 import syntax
      "@yfiles/replace-legacy-imports": "error",
      // Enforce BaseClass() wrapper for interfaces
      "@yfiles/fix-implements-using-baseclass": "error",
    },
  }
);
```

### Installation

```bash
npm i -D eslint typescript typescript-eslint @yfiles/eslint-plugin
```

### Usage

```bash
# Lint all files
npx eslint .

# Auto-fix issues
npx eslint . --fix
```

## TypeScript Template (Minimal)

```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License
} from '@yfiles/yfiles'
import licenseData from '../../../lib/license.json'

// Register license FIRST
License.value = licenseData

// Initialize GraphComponent
const graphComponent = new GraphComponent('#graphComponent')

// Enable editing
graphComponent.inputMode = new GraphEditorInputMode()

// Fit viewport
graphComponent.fitGraphBounds()
```

## TypeScript Template (With Styling)

```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License,
  ShapeNodeStyle,
  PolylineEdgeStyle
} from '@yfiles/yfiles'
import licenseData from '../../../lib/license.json'

License.value = licenseData

const graphComponent = new GraphComponent('#graphComponent')
const graph = graphComponent.graph

// Configure default styles
graph.nodeDefaults.style = new ShapeNodeStyle({
  shape: 'round-rectangle',
  fill: '#0b7189',
  stroke: '#042d37'
})

graph.edgeDefaults.style = new PolylineEdgeStyle({
  stroke: '2px #662b00'
})

graphComponent.inputMode = new GraphEditorInputMode()
graphComponent.fitGraphBounds()
```

## TypeScript Template (With Sample Graph)

```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License,
  ShapeNodeStyle,
  Rect
} from '@yfiles/yfiles'
import licenseData from '../../../lib/license.json'

License.value = licenseData

const graphComponent = new GraphComponent('#graphComponent')
const graph = graphComponent.graph

graph.nodeDefaults.style = new ShapeNodeStyle({
  shape: 'round-rectangle',
  fill: '#0b7189'
})

graphComponent.inputMode = new GraphEditorInputMode()

// Create sample nodes
const node1 = graph.createNode(new Rect(0, 0, 60, 40))
const node2 = graph.createNode(new Rect(150, 0, 60, 40))
const node3 = graph.createNode(new Rect(75, 100, 60, 40))

// Create edges
graph.createEdge(node1, node3)
graph.createEdge(node2, node3)

graphComponent.fitGraphBounds()
```

## JavaScript Template

```javascript
import {
  GraphComponent,
  GraphEditorInputMode,
  License,
  ShapeNodeStyle
} from '@yfiles/yfiles'
import licenseData from '../../../lib/license.json'

License.value = licenseData

const graphComponent = new GraphComponent('#graphComponent')
const graph = graphComponent.graph

graph.nodeDefaults.style = new ShapeNodeStyle({
  shape: 'round-rectangle',
  fill: '#0b7189'
})

graphComponent.inputMode = new GraphEditorInputMode()
graphComponent.fitGraphBounds()
```

## README Template

```markdown
# $ARGUMENTS

A yFiles for HTML application.

## Running

```bash
npm start
```

Navigate to the demo URL shown in the terminal.

## Description

[Add description here]
```
