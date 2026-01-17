# Contributing Guide

Thank you for your interest in the Microverse project! We welcome all forms of contribution, including but not limited to code, documentation, tests, feedback, and suggestions.

## 🤝 How to Contribute

### Report Issues

If you find a bug or have feature suggestions, please:

1. First check [existing Issues](https://github.com/KsanaDock/Microverse/issues) to ensure the problem hasn't been reported
2. Create a new Issue and provide the following information:
   - Clear problem description
   - Reproduction steps (if it's a bug)
   - Expected behavior and actual behavior
   - System environment information (operating system, Godot version, etc.)
   - Relevant screenshots or logs (if applicable)

### Submit Code

#### Preparation

1. Fork this project to your GitHub account
2. Clone your Fork locally:
   ```bash
   git clone https://github.com/KsanaDock/Microverse.git
   cd microverse
   ```
3. Add the upstream repository:
   ```bash
   git remote add upstream https://github.com/KsanaDock/Microverse.git
   ```

#### Development Process

1. Create a new feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Develop:
   - Follow the project's code style
   - Add necessary comments
   - Ensure code runs correctly

3. Commit your changes:
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

4. Push to your Fork:
   ```bash
   git push origin feature/your-feature-name
   ```

5. Create a Pull Request

## 📝 Code Standards

### GDScript Coding Standards

1. **Naming Conventions**:
   - Use snake_case for variables and functions: `my_variable`, `calculate_damage()`
   - Use UPPER_CASE for constants: `MAX_HEALTH`, `DEFAULT_SPEED`
   - Use PascalCase for class names: `CharacterManager`, `DialogService`

2. **Indentation and Formatting**:
   - Use Tab indentation (Godot default)
   - Maximum line length 100 characters
   - One blank line between functions

3. **Comments**:
   - Add comments for complex logic
   - Public functions should have documentation comments
   - Use English comments

4. **Example**:
   ```gdscript
   # Calculate distance between characters
   # @param character1: First character
   # @param character2: Second character
   # @return: Distance between the two characters
   func calculate_distance(character1: Node2D, character2: Node2D) -> float:
       var distance = character1.global_position.distance_to(character2.global_position)
       return distance
   ```

### File Organization

1. **Script Files**:
   - Organize by functionality modules in the `script/` directory
   - Place AI-related scripts in `script/ai/`
   - Place UI-related scripts in `script/ui/`

2. **Scene Files**:
   - Character scenes in `scene/characters/`
   - UI scenes in `scene/ui/`
   - Map scenes in `scene/maps/`

3. **Resource Files**:
   - Image resources in `asset/` subdirectories
   - Font files in `asset/fonts/`

## 🧪 Testing

Although the project currently doesn't have an automated testing framework, please ensure:

1. Your code has no errors in the Godot editor
2. Relevant features work correctly
3. Existing functionality is not broken

## 📚 Documentation

If your contribution involves new features or API changes:

1. Update relevant documentation files
2. Add appropriate comments in the code
3. Update README.md if necessary

## 🔄 Pull Request Process

1. **PR Title**: Use a clear title describing your changes
   - `feat: add new AI character system`
   - `fix: fix dialogue system memory leak`
   - `docs: update API documentation`

2. **PR Description**:
   - Describe your changes
   - Explain the reason for changes
   - List related Issues (if any)
   - Provide testing instructions

3. **Code Review**:
   - Maintainers will review your code
   - Make necessary modifications based on feedback
   - PR will be merged after all checks pass

## 🎯 Contribution Areas

We especially welcome contributions in the following areas:

### Core Features
- AI dialogue system optimization
- New AI service provider integration
- Character behavior and decision systems
- Memory system improvements

### User Interface
- UI/UX improvements
- New themes and styles
- Accessibility enhancements
- Mobile device adaptation

### Content Creation
- New characters and backstories
- Scene and map design
- Sound effects and music
- Localization and translation

### Technical Improvements
- Performance optimization
- Code refactoring
- Error handling improvements
- Logging and debugging tools

### Documentation and Tutorials
- API documentation
- Usage tutorials
- Development guides
- Example projects

## 🏷️ Commit Message Standards

Use the following prefixes to identify commit types:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation update
- `style:` Code formatting (no functional change)
- `refactor:` Code refactoring
- `test:` Test-related
- `chore:` Build process or auxiliary tool changes

Examples:
```
feat: add Kimi AI model support
fix: fix character collision detection issue
docs: update API configuration documentation
```

## 📞 Contact

If you have any questions or need help:

- Create an Issue for discussion
- Email: ksanadock@example.com
- Join our community discussions

## 📄 License

By contributing code, you agree that your contribution will be released under the MIT License.

---

Thank you again for your contribution! Every contribution makes Microverse better.