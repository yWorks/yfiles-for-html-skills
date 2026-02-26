# Changelog

All notable changes to the yFiles Claude Plugin will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-02-10

### Added
- ESLint plugin documentation in `yfiles-init` skill
  - Comprehensive ESLint configuration guide in reference.md covering installation, flat config, and legacy .eslintrc
  - Detailed explanation of all 8 yFiles ESLint rules
  - Complete eslint.config.mjs example in examples.md
  - TypeScript configuration guidance for typed linting
  - Added ESLint setup to implementation checklist
- ESLint rule notes across multiple skills:
  - `yfiles-nodestyle-basic`, `yfiles-nodestyle-configure`, `yfiles-nodestyle-interaction`, `yfiles-nodestyle-advanced`: Note about `@yfiles/fix-implements-using-baseclass` rule
  - `yfiles-interactivity`: Note about `@yfiles/replace-legacy-event-listeners` rule for correct event handling
  - `yfiles-graphbuilder`: Warning about `@yfiles/suggest-setter-methods` rule for readonly properties
- ESLint integration feature in README.md

### Changed
- Updated `yfiles-init` skill implementation steps to include ESLint configuration as recommended Step 4

## [0.1.0] - 2026-02-09

### Added

#### Foundation Skills
- **yfiles-init** - Initialize yFiles applications
  - License registration pattern
  - GraphComponent setup
  - Input mode configuration
  - Default styles initialization

- **yfiles-graphbuilder** - Build graphs from data
  - GraphBuilder for node/edge data
  - TreeBuilder for hierarchical structures
  - AdjacencyGraphBuilder for adjacency data
  - Data binding patterns
  - ID mapping and parent relationships

- **yfiles-layout** - Apply automatic layouts
  - HierarchicalLayout configuration
  - OrganicLayout settings
  - TreeLayout options
  - CircularLayout, OrthogonalLayout, RadialLayout
  - LayoutExecutor patterns
  - Algorithm selection guide

#### Custom Styling Skills
- **yfiles-nodestyle-basic** - Basic custom node styles
  - NodeStyleBase extension
  - createVisual implementation
  - updateVisual with caching
  - SVG rendering patterns
  - Performance optimization
  - 10 complete examples

- **yfiles-nodestyle-configure** - Configurable styles
  - Constructor parameters
  - node.tag data binding
  - TextRenderSupport for text
  - Dynamic styling
  - 8 complete examples

- **yfiles-nodestyle-interaction** - Hit testing and edge cropping
  - isHit() implementation
  - getOutline() for edges
  - GeneralPath API
  - Custom shape hit testing
  - 10 complete examples

- **yfiles-nodestyle-advanced** - Advanced features
  - isVisible() viewport culling
  - getBounds() custom bounds
  - Group node styles
  - Folding support
  - 9 complete examples

#### Interactivity Skills
- **yfiles-interactivity** - Interactive features
  - Tooltips with query-item-tool-tip
  - Context menus with populate-item-context-menu
  - Graph search with highlighting
  - GraphOverviewComponent
  - Click events (single, double, right-click)
  - Selection events
  - Hover effects with ItemHoverInputMode
  - 15 complete examples

### Documentation
- Comprehensive README with installation instructions
- Individual SKILL.md files for each skill (77-88 lines each)
- Complete examples.md for each skill (7-15 examples each)
- Detailed reference.md for each skill with API documentation
- Cross-references between related skills
- MCP tool integration documentation

### Features
- Progressive disclosure structure
- Real code examples from official yFiles demos
- yFiles MCP server integration
- Rich trigger keywords for automatic activation
- Best practices and common patterns
- Support for yFiles for HTML 3.0+

## [Unreleased]

### Planned
- Edge style customization skill
- Label style customization skill
- Port style customization skill
- Graph editing operations skill (undo/redo, clipboard)
- GraphML I/O skill
- Advanced layout configuration skill
- Animation and morphing skill
- Table and swimlane layout skill

---

## Version History

- **0.2.0** (2026-02-10) - Added comprehensive ESLint plugin integration
- **0.1.0** (2026-02-09) - Initial release with 8 comprehensive skills
