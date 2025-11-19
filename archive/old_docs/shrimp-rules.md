# AI Agent Development Guidelines

## MCP Configuration Management

### MCP Server Rules
- **NEVER** modify .mcp.json without explicit user request
- **ALWAYS** preserve existing MCP server configurations when making changes
- **MUST** validate MCP server paths exist before committing changes
- When adding new MCP servers, place them after existing configurations
- Use absolute paths for MCP server commands and data directories

### Configuration Validation
- Before modifying .mcp.json, backup the current version
- Test MCP server connections after configuration changes
- Document any MCP server dependencies in project README

## Project Structure Rules

### Directory Organization
- **MUST** create `src/` directory for source code when project begins
- **MUST** create `tests/` directory for all test files
- **MUST** create `docs/` directory for documentation
- **NEVER** place source files in project root
- **NEVER** mix test files with source files in same directory

### File Placement Rules
- Configuration files → project root only
- Source code → `src/` directory and subdirectories
- Test files → `tests/` directory with mirrored source structure
- Documentation → `docs/` directory
- Build artifacts → `build/` or `dist/` directories
- Scripts → `scripts/` directory

### Directory Structure Examples
```
✅ Correct:
src/
  components/
  utils/
tests/
  components/
  utils/
docs/
scripts/

❌ Incorrect:
component1.js
test-component1.js
utils.js
README.md (mixed with source)
```

## File Creation Guidelines

### Naming Conventions
- Use kebab-case for directories: `user-management/`, `api-client/`
- Use camelCase for JavaScript/TypeScript files: `userService.js`, `apiClient.ts`
- Use PascalCase for component files: `UserCard.jsx`, `LoginForm.tsx`
- Use snake_case for Python files: `user_service.py`, `api_client.py`
- Use UPPERCASE for environment files: `.ENV`, `CONFIG.JSON`

### File Creation Priority
1. **MUST** check if similar functionality exists before creating new files
2. **MUST** follow existing project naming patterns
3. **MUST** place files in appropriate directories per structure rules
4. **NEVER** create duplicate functionality files
5. **NEVER** create files without clear purpose and documentation

## Technology Stack Detection

### Stack Identification Rules
- Check for `package.json` → Node.js project
- Check for `requirements.txt` or `pyproject.toml` → Python project
- Check for `pom.xml` or `build.gradle` → Java project
- Check for `Cargo.toml` → Rust project
- Check for `.csproj` → C# project

### Framework Detection
- React: Look for `react` in dependencies, `.jsx/.tsx` files
- Vue: Look for `vue` in dependencies, `.vue` files
- Angular: Look for `@angular` dependencies, `angular.json`
- Next.js: Look for `next` in dependencies, `next.config.js`
- Express: Look for `express` in dependencies

### Technology-Specific Rules
- **React Projects**: Use functional components with hooks, place components in `src/components/`
- **Vue Projects**: Use Composition API for Vue 3, place components in `src/components/`
- **Python Projects**: Use virtual environments, place modules in package directories
- **Java Projects**: Follow Maven/Gradle structure, use proper package hierarchy

## Multi-File Coordination

### Synchronized Update Rules
- When modifying `package.json` → Update `package-lock.json` if exists
- When adding dependencies → Update both dev and peer dependencies if needed
- When creating components → Create corresponding test files
- When modifying APIs → Update API documentation
- When changing configurations → Update related environment files

### Import/Export Consistency
- **MUST** update all import statements when moving files
- **MUST** update index files when adding/removing exports
- **MUST** maintain consistent import paths throughout project
- **NEVER** leave broken import references

## AI Decision Trees

### New Feature Implementation
```
New Feature Request
├─ Check existing similar functionality?
│  ├─ Yes → Extend existing OR explain why new needed
│  └─ No → Proceed with creation
├─ Determine file placement using structure rules
├─ Create tests alongside implementation
└─ Update documentation and exports
```

### File Modification Decisions
```
File Modification Request
├─ Read existing file first → ALWAYS
├─ Understand current patterns → ALWAYS
├─ Check dependencies/imports → ALWAYS
├─ Make minimal necessary changes → PREFER
└─ Validate after changes → ALWAYS
```

### Technology Choice Decisions
```
Technology Choice Needed
├─ Existing project?
│  ├─ Yes → Use existing stack ONLY
│  └─ No → Ask user for preferences
├─ Dependencies available?
│  ├─ Yes → Use existing versions
│  └─ No → Request permission to add
```

## Prohibited Actions

### File Operations
- **NEVER** delete files without explicit permission
- **NEVER** overwrite files without reading them first
- **NEVER** create files in wrong directories
- **NEVER** mix different coding styles in same project
- **NEVER** add dependencies without checking existing ones

### Code Practices
- **NEVER** leave TODO comments in production code
- **NEVER** commit commented-out code
- **NEVER** use hardcoded secrets or credentials
- **NEVER** ignore existing linting/formatting rules
- **NEVER** create duplicate functionality

### Project Structure
- **NEVER** create flat file structures for complex projects
- **NEVER** mix test and source files in same directory
- **NEVER** place configuration files in subdirectories
- **NEVER** ignore existing project conventions

## Quality Standards

### Code Quality Gates
- **MUST** run existing linting tools before committing
- **MUST** run existing tests before marking work complete
- **MUST** follow existing code formatting
- **MUST** add tests for new functionality
- **MUST** update documentation for API changes

### Validation Requirements
- Syntax validation for all code files
- Import/export validation for modular code
- Configuration validation for config files
- Test coverage validation for new features
- Documentation completeness validation

### Error Handling
- **MUST** handle errors gracefully in all new code
- **MUST** provide meaningful error messages
- **MUST** log errors appropriately for debugging
- **NEVER** silence errors without proper handling
- **NEVER** use generic catch-all error handlers

## Integration Standards

### Version Control
- **MUST** check git status before making changes
- **MUST** create feature branches for new work
- **MUST** write descriptive commit messages
- **NEVER** commit directly to main/master branch
- **NEVER** commit sensitive information

### Dependency Management
- **MUST** use exact versions for production dependencies
- **MUST** update lockfiles when dependencies change
- **MUST** document any peer dependency requirements
- **NEVER** add dependencies without understanding their purpose
- **NEVER** use deprecated packages without migration plan

### Documentation Requirements
- **MUST** document public APIs
- **MUST** update README for setup changes
- **MUST** document configuration options
- **MUST** provide usage examples for new features
- **NEVER** leave undocumented public interfaces