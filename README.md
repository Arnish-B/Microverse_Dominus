# Microverse

[Chinese](README.md) | **English**

<div align="center">

[![KsanaDock](asset/pics/KsanaDock.png)](https://www.ksanadock.com)

**KsanaDock | TimeSpace Dock**

Help you easily DIY your own version of Microverse and create unique AI worlds and characters.

[Visit www.ksanadock.com](https://www.ksanadock.com)

</div>

---

A god-like sandbox game built on Godot 4, featuring a multi-agent AI social simulation system. In this virtual world, AI characters have independent thoughts and memories, can autonomously engage in social interactions, complete tasks, and develop complex social relationships through continuous communication.

## 📸 Project Preview

<div align="center">

![Project Preview](asset/pics/office.png)

*AI characters interacting in an office scene*

</div>

## 🌟 Project Features

- **Sandbox AI Society**: Similar to Stanford AI Town, AI characters live and interact autonomously in an open world
- **Multi-Agent Ecosystem**: Support multiple AI characters simultaneously engaging in complex social interactions within scenes
- **Intelligent Dialogue System**: Natural dialogue based on large language models, supporting multiple API providers
- **Persistent Memory System**: AI characters have long-term memory capabilities, able to remember historical conversations and events, forming continuous life experiences
- **Autonomous Task Management**: AI characters can autonomously accept, execute, and manage various tasks, demonstrating realistic work life
- **Environment Perception**: AI characters can perceive surrounding environments and other characters' states, responding accordingly
- **Multi-AI Service Integration**: Support for OpenAI, Claude, Gemini, DeepSeek, Doubao, Kimi, and other AI services

## 🎮 Sandbox Game Features

### 🤖 AI Character Ecosystem
- 8 preset AI characters, each with unique personalities, backstories, and behavior patterns
- Characters can freely move, explore, and interact in the virtual world
- Support for character state management, emotional changes, and autonomous behavior decisions
- AI characters respond realistically based on environmental and social conditions

### 💬 Natural Social System
- Natural language dialogue based on large language models, supporting multi-turn deep conversations
- Dynamic dialogue bubble UI showing interactions between characters in real-time
- Complete dialogue history recording and playback functionality
- Support for group discussions, private conversations, and random social interactions

### 🧠 Intelligent Memory and Learning
- Persistent long-term memory storage system
- AI characters can learn and adapt to environmental changes
- Formatted memory storage and intelligent retrieval
- Personalized behavior development based on memories

### 📋 Autonomous Task Ecosystem
- Automatic task creation, intelligent assignment, and real-time tracking
- Priority-based task management system
- Dynamic monitoring of task completion status
- Task collaboration and competition mechanisms between AI characters

## 🛠️ Tech Stack

- **Game Engine**: Godot 4.3+
- **Programming Language**: GDScript
- **AI Integration**: REST API calls
- **Data Storage**: Local JSON storage
- **UI Framework**: Godot built-in UI system

## 📋 System Requirements

### Development Environment
- Godot 4.3 or higher version

### Supported Platforms
- **Windows**: Windows 10/11 (64-bit)
- **macOS**: macOS 10.15+ (Intel/Apple Silicon)
- **Linux**: Ubuntu 18.04+, Fedora 32+, Arch Linux, and other mainstream distributions
- **Android**: Android 6.0+ (API Level 23+)

### Hardware Requirements
- **Minimum Configuration**: 4GB RAM, 1GB available storage
- **Recommended Configuration**: 8GB RAM, 2GB available storage
- **Network**: Stable internet connection (for AI API calls)

### Notes
- Android platform requires additional platform-specific configuration
- All platforms need valid AI service API keys for proper dialogue functionality

## 🚀 Quick Start

### 1. Clone the Project
```bash
git clone https://github.com/KsanaDock/Microverse.git
cd microverse
```

### 2. Open the Project
1. Launch Godot Editor
2. Click the "Import" button
3. Select the `project.godot` file in the project root directory
4. Click "Import and Edit"

### 3. Configure API
1. Run the game
2. Press ESC to open the settings interface
3. Configure your AI service provider and API keys in the API settings
4. Supported providers:
   - OpenAI (GPT-3.5, GPT-4)
   - Anthropic Claude
   - Google Gemini
   - DeepSeek
   - ByteDance Doubao
   - Moonshot Kimi
   - Ollama (local deployment)

### 4. Start Playing
1. Select a map (currently supports office scene)
2. Use WASD keys to move your character
3. Press T to start a conversation with an AI character
4. Press L to end the conversation
5. Press ` to open the console

## 🎯 Usage Instructions

### Basic Controls
- **Move**: WASD keys or arrow keys
- **Sit Down**: Spacebar
- **Start Conversation**: T key
- **End Conversation**: L key
- **Open Settings**: ESC key
- **Save/Load**: F1 key
- **Console**: ` key (backtick)

### AI Characters Introduction
- **Alice**: Friendly project manager
- **Grace**: Professional data analyst
- **Jack**: Creative designer
- **Joe**: Technology expert
- **Lea**: Marketing expert
- **Monica**: HR specialist
- **Stephen**: Financial analyst
- **Tom**: Software development engineer

### Advanced Features
- **Memory Viewing**: View AI character memories in the console
- **Task Management**: Assign and manage tasks for AI characters
- **Scene Switching**: Support for multiple scene maps
- **Save System**: Save and load game states

## 🔧 Development Guide

### Project Structure
```
office/
├── asset/          # Game resource files
├── scene/          # Scene files
├── script/         # Script files
│   ├── ai/         # AI-related scripts
│   └── ui/         # UI-related scripts
└── docs/           # Documentation files
```

### Core Systems
- **APIManager**: API call management
- **DialogManager**: Dialog system management
- **MemoryManager**: Memory system management
- **CharacterManager**: Character management
- **TaskManager**: Task management

### Extension Development
- Add new AI characters
- Create new scene maps
- Integrate new AI service providers
- Extend dialogue functionality

## 🎮 Steam Version Coming Soon

<div align="center">

![Microverse In Box](asset/pics/Cover.png)

**"Microverse In Box" is coming to Steam!**

[![Steam](https://img.shields.io/badge/Steam-000000?style=for-the-badge&logo=steam&logoColor=white)](https://store.steampowered.com/app/3902630/Microverse_In_Box/)

[🎯 **Add to Steam Wishlist**](https://store.steampowered.com/app/3902630/Microverse_In_Box/) | [📖 **View Steam Page**](https://store.steampowered.com/app/3902630/Microverse_In_Box/)

---

**📝 About This Open Source Project**: This repository contains the initial Demo version of "Microverse In Box" from June 2025, provided for developers and enthusiasts to learn and reference. The complete game will be released on the Steam platform, featuring more functionality, optimizations, and content.

</div>

## 🤝 Contributing Guide

Contributions are welcome! Please follow these steps:

1. Fork this project
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Create a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Godot Game Engine Team
- Various AI Service Providers
- Open Source Community Contributors
- Art Assets: [LimeZu](https://limezu.itch.io/) - Thank you for providing beautiful game assets
- Server provided by dartnode
[![Powered by DartNode](https://dartnode.com/branding/DN-Open-Source-sm.png)](https://dartnode.com "Powered by DartNode - Free VPS for Open Source")

## 📞 Contact

<div align="center">

![KsanaDock Business Card](asset/pics/时空码头.png)

</div>

For questions or suggestions, please contact us through:

- Submit an Issue: [GitHub Issues](https://github.com/KsanaDock/Microverse/issues)
- Official Website: [KsanaDock](https://www.ksanadock.com)

## 🌐 Follow Us

<div align="center">

### Follow our latest updates on social media

<table>
<tr>
<td align="center" width="200">
<a href="https://www.xiaohongshu.com/user/profile/653c5f81000000000301f274">
<img src="https://img.shields.io/badge/Xiaohongshu-FF2442?style=for-the-badge&logo=xiaohongshu&logoColor=white" alt="Xiaohongshu"/>
<br/>
<strong>Xiaohongshu</strong>
<br/>
<sub>Creative Sharing</sub>
</a>
</td>
<td align="center" width="200">
<a href="https://space.bilibili.com/336052319">
<img src="https://img.shields.io/badge/Bilibili-00A1D6?style=for-the-badge&logo=bilibili&logoColor=white" alt="Bilibili"/>
<br/>
<strong>Bilibili</strong>
<br/>
<sub>Video Content</sub>
</a>
</td>
<td align="center" width="200">
<a href="https://github.com/KsanaDock">
<img src="https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"/>
<br/>
<strong>GitHub</strong>
<br/>
<sub>Source Code & Updates</sub>
</a>
</td>
</tr>
<tr>
<td align="center" width="200">
<a href="https://x.com/KsanaDock">
<img src="https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white" alt="X"/>
<br/>
<strong>X (Twitter)</strong>
<br/>
<sub>Latest News & Discussion</sub>
</a>
</td>
<td align="center" width="200">
<a href="https://store.steampowered.com/app/3902630/Microverse_In_Box/">
<img src="https://img.shields.io/badge/Steam-000000?style=for-the-badge&logo=steam&logoColor=white" alt="Steam"/>
<br/>
<strong>Steam</strong>
<br/>
<sub>Game Release & Updates</sub>
</a>
</td>
<td align="center" width="200">
<a href="https://www.youtube.com/@KsanaDock">
<img src="https://img.shields.io/badge/YouTube-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="YouTube"/>
<br/>
<strong>YouTube</strong>
<br/>
<sub>Demos & Tutorials</sub>
</a>
</td>
</tr>
</table>

</div>

---

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=KsanaDock/Microverse&type=date&legend=top-left)](https://www.star-history.com/#KsanaDock/Microverse&type=date&legend=top-left)

**Note**: Using this project requires valid AI service API keys. Please ensure compliance with the terms and conditions of each AI service provider.