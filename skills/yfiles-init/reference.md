# yFiles Init - API Reference

Common patterns and API usage for initialization.

## GraphComponent Constructor Options

### Basic (selector string)
```typescript
new GraphComponent('#graphComponent')
new GraphComponent('.graph-container')
```

### With HTMLElement
```typescript
const element = document.getElementById('graph')
new GraphComponent(element)
```

### With configuration object
```typescript
new GraphComponent({
  selector: '#graphComponent',
  graph: customGraph,
  inputMode: new GraphViewerInputMode(),
  maximumZoom: 4,
  minimumZoom: 0.1
})
```

## Input Mode Options

### GraphEditorInputMode (Full Editing)
```typescript
graphComponent.inputMode = new GraphEditorInputMode({
  allowCreateNode: true,
  allowCreateEdge: true,
  allowEditLabel: true,
  deletableItems: 'all'
})
```

### GraphViewerInputMode (Read-Only)
```typescript
graphComponent.inputMode = new GraphViewerInputMode({
  clickableItems: 'node',
  focusableItems: 'node',
  selectableItems: 'none'
})
```

## Style Configuration

### Node Styles
```typescript
import { ShapeNodeStyle, RectangleNodeStyle } from '@yfiles/yfiles'

graph.nodeDefaults.style = new ShapeNodeStyle({
  shape: 'ellipse', // or 'rectangle', 'round-rectangle', 'triangle'
  fill: '#0b7189',
  stroke: '2px #042d37'
})
```

### Edge Styles
```typescript
import { PolylineEdgeStyle, Arrow, ArrowType } from '@yfiles/yfiles'

graph.edgeDefaults.style = new PolylineEdgeStyle({
  stroke: '2px #662b00',
  targetArrow: new Arrow({
    type: ArrowType.TRIANGLE,
    fill: '#662b00'
  })
})
```

### Label Styles
```typescript
import { DefaultLabelStyle } from '@yfiles/yfiles'

graph.nodeDefaults.labels.style = new DefaultLabelStyle({
  font: '12px Arial',
  textFill: '#000000',
  backgroundFill: '#ffffff'
})
```

## License Import Paths

Relative paths from demo location to `lib/license.json`:

| Demo Location | Import Path |
|---------------|-------------|
| `demos-ts/category/demo/` | `../../../lib/license.json` |
| `demos-ts/demo/` | `../../lib/license.json` |
| `demos-js/category/demo/` | `../../../lib/license.json` |
| Custom location | Adjust as needed |

## Common Import Patterns

### Minimal imports
```typescript
import { GraphComponent, License } from '@yfiles/yfiles'
```

### With editing
```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License
} from '@yfiles/yfiles'
```

### With styling
```typescript
import {
  GraphComponent,
  GraphEditorInputMode,
  License,
  ShapeNodeStyle,
  PolylineEdgeStyle,
  DefaultLabelStyle
} from '@yfiles/yfiles'
```

### With layout
```typescript
import {
  GraphComponent,
  License,
  HierarchicalLayout,
  LayoutExecutor
} from '@yfiles/yfiles'
```

### With geometry
```typescript
import {
  GraphComponent,
  License,
  Rect,
  Point,
  Size
} from '@yfiles/yfiles'
```

## TypeScript Configuration

Demos typically inherit from root `tsconfig.json`. Individual demos may override:

```json
{
  "extends": "../../tsconfig.json",
  "compilerOptions": {
    "outDir": "./dist"
  },
  "include": ["*.ts"]
}
```

## ESLint Configuration (Recommended)

The official `@yfiles/eslint-plugin` is **highly recommended** for yFiles projects. It catches common mistakes from the deprecated yFiles 2.6 API and enforces yFiles 3.0 best practices. This is especially valuable when using LLMs, as they may be trained on older yFiles versions.

### Why Use the yFiles ESLint Plugin?

- Automatically fixes legacy yFiles 2.6 patterns
- Catches patterns that compile but fail at runtime
- Enforces proper `BaseClass()` usage for interfaces
- Migrates old type and member names
- Suggests correct setter methods for readonly properties

### Installation

```bash
npm i -D eslint typescript typescript-eslint @yfiles/eslint-plugin
```

### Configuration (Flat Config - ESLint v9)

Create `eslint.config.mjs` in your project root:

```javascript
// eslint.config.mjs
import tseslint from "typescript-eslint";
import yfilesconfigs from "@yfiles/eslint-plugin/configs";

export default tseslint.config(
  // 1) TypeScript rules (type-checked)
  ...tseslint.configs.recommendedTypeChecked,

  // 2) yFiles plugin preset (type-checked)
  yfilesconfigs.recommendedTypeChecked,

  // 3) Configure TypeScript project for typed linting
  {
    languageOptions: {
      parserOptions: {
        project: ["./tsconfig.json"],
        tsconfigRootDir: import.meta.dirname,
      },
    },
  },
);
```

### Key Rules

The plugin includes these important rules:

- **`@yfiles/replace-legacy-imports`** - Rewrites `"yfiles"` to `"@yfiles/yfiles"`
- **`@yfiles/replace-legacy-fqns`** - Replaces `yfiles.view.GraphComponent` with named imports
- **`@yfiles/replace-legacy-event-listeners`** - Updates `addListener` to `addEventListener`
- **`@yfiles/suggest-setter-methods`** - Warns on readonly property assignments like `node.layout = ...`
- **`@yfiles/migrate-type-names`** - Renames legacy yFiles 2.6 types to yFiles 3.0 names
- **`@yfiles/migrate-member-names`** - Renames legacy member names
- **`@yfiles/fix-implements-using-baseclass`** - Enforces `BaseClass()` wrapper for yFiles interfaces
- **`@yfiles/remove-legacy-dollar-class`** - Removes obsolete `.$class` references

### Available Presets

- `yfilesconfigs.recommended` - Curated default rules (non-type-checked)
- `yfilesconfigs.all` - All rules enabled (non-type-checked)
- `yfilesconfigs.recommendedTypeChecked` - Default rules with TypeScript type checking
- `yfilesconfigs.allTypeChecked` - All rules with TypeScript type checking

### Legacy .eslintrc Configuration

For projects still using `.eslintrc`:

```javascript
// .eslintrc.cjs
module.exports = {
  plugins: ["@yfiles"],
  rules: {
    "@yfiles/replace-legacy-imports": "error",
    "@yfiles/replace-legacy-fqns": "error",
    "@yfiles/replace-legacy-event-listeners": "error",
    "@yfiles/suggest-setter-methods": "error",
    "@yfiles/migrate-type-names": "error",
    "@yfiles/migrate-member-names": "error",
    "@yfiles/fix-implements-using-baseclass": "error",
    "@yfiles/remove-legacy-dollar-class": "error",
  },
};
```

### Running ESLint

```bash
# Lint all files
npx eslint .

# Lint with auto-fix
npx eslint . --fix

# Lint specific files
npx eslint src/**/*.ts
```

### TypeScript Configuration for Linting

For optimal results with type-checked rules, ensure your `tsconfig.json` includes all files you want to lint:

```json
{
  "compilerOptions": {
    "strict": true,
    "target": "ES2020",
    "module": "ES2020"
  },
  "include": [
    "src/**/*.ts",
    "src/**/*.tsx"
  ]
}
```

For monorepos, consider a dedicated `tsconfig.eslint.json`:

```json
{
  "extends": "./tsconfig.json",
  "include": [
    "src/**/*.ts",
    "tests/**/*.ts"
  ]
}
```

Reference it in your ESLint config:

```javascript
{
  languageOptions: {
    parserOptions: {
      project: ["./tsconfig.eslint.json"],
      tsconfigRootDir: import.meta.dirname,
    },
  },
}
```

## Testing the Setup

After creating files, verify:

1. **Files exist**: `index.html`, `index.ts` (or `.js`), optional `README.md`
2. **License loads**: No console errors about license
3. **GraphComponent renders**: Visible viewport in browser
4. **Interaction works**: Can create nodes/edges (if using GraphEditorInputMode)
5. **ESLint passes**: `npx eslint .` shows no errors (if configured)

Common errors:
- `License not valid`: Check license import path
- `GraphComponent is not a constructor`: Check imports
- Blank screen: Check CSS selector matches HTML element ID
- ESLint errors about BaseClass: See nodestyle skills for proper interface implementation
