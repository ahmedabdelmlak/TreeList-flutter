# 📝 TreeList - Hierarchical Note Taking App

> A powerful desktop-style note-taking application with hierarchical organization, modern UI, and advanced productivity features. Built for speed, accessibility, and cross-platform compatibility.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![JavaScript](https://img.shields.io/badge/JavaScript-ES6+-yellow.svg)](https://developer.mozilla.org/en-US/docs/Web/JavaScript)
[![CSS3](https://img.shields.io/badge/CSS3-Modern-blue.svg)](https://developer.mozilla.org/en-US/docs/Web/CSS)
[![Responsive](https://img.shields.io/badge/Design-Responsive-green.svg)](https://developer.mozilla.org/en-US/docs/Learn/CSS/CSS_layout/Responsive_Design)

## 🚀 Live Demo

[Try TreeList Online](https://ahmedabdelmlak.github.io/TreeList/) *(Coming soon)*





*Screenshots coming soon*

## 🚀 Quick Start

### Windows:
- Double-click `start.bat`

### Mac/Linux:
- Double-click `start.sh` (or run `./start.sh` in terminal)

### Manual:
- Open `index.html` in your web browser

## ✨ Features

### 🖥️ Desktop Experience
- **Native App Feel**: Custom titlebar and window controls
- **Focus Mode**: Distraction-free writing (F11)
- **Dark/Light Mode**: Eye-friendly themes with system preference detection
- **Responsive Design**: Works perfectly on desktop, tablet, and mobile

### 📁 File Management
- **Multiple Formats**: Save as JSON, export to Markdown, Plain Text
- **Smart Auto-Save**: Local storage backup every 5 seconds
- **File Operations**: New, Open, Save, Save As with keyboard shortcuts
- **Import/Export**: Graph formats (Cytoscape, Mermaid, DOT, Adjacency List)

### ⌨️ Keyboard Shortcuts
- **File Operations**: 
  - `Ctrl+N`: New file
  - `Ctrl+O`: Open file
  - `Ctrl+S`: Save file
  - `Ctrl+Shift+S`: Save As
  - `Ctrl+F`: Focus search
- **Navigation**:
  - `F11`: Toggle focus mode
  - `Tab/Shift+Tab`: Navigate between notes
  - `↑/↓`: Move between notes
  - `Ctrl+Enter`: Add new note
  - `Ctrl+Delete`: Delete current note
- **View**:
  - `Alt+E`: Expand all notes
  - `Alt+C`: Collapse all notes
  - `Alt+D`: Toggle dark mode

### 🔍 Advanced Search
- **Smart Search**: Real-time search with suggestions
- **Partial Matching**: Find notes with partial text matches
- **Search Navigation**: Arrow keys to navigate suggestions
- **Quick Clear**: Escape to clear search

### ♿ Accessibility
- **Screen Reader Support**: Full ARIA labels and live regions
- **High Contrast**: Automatic high contrast mode detection
- **Reduced Motion**: Respects user motion preferences
- **Keyboard Navigation**: Complete keyboard accessibility
- **Touch Friendly**: Optimized for touch devices

## 📁 File Management

- **Save Location**: Files are saved to your Downloads folder by default
- **File Format**: JSON files (.json) for easy backup and sharing
- **Auto-backup**: Local storage backup every 10 seconds
- **Cross-platform**: Files work on any computer with this app

## 🎯 How to Use

1. **Create Notes**: Click "Add Chapter" or use existing notes
2. **Organize**: Use ➕ to add sub-notes, arrows to collapse sections
3. **Save Work**: Use Ctrl+S to save, or it auto-saves every 10 seconds
4. **File Operations**: Use File menu or keyboard shortcuts
5. **Share**: Save files and share the .json files with others

## 🔧 Technical Details

- **No Installation Required**: Pure HTML/CSS/JavaScript - just extract and run
- **Offline First**: Works completely offline with local storage
- **Cross-Platform**: Windows, Mac, Linux, iOS, Android compatible
- **Modern Browsers**: Optimized for Chrome, Firefox, Safari, Edge
- **Performance Monitoring**: Built-in performance tracking and optimization
- **Mobile Responsive**: Touch-optimized interface for all screen sizes
- **PWA Ready**: Can be installed as a Progressive Web App

## � Installation

### Option 1: Download & Run Locally
```bash
# Clone the repository
git clone https://github.com/ahmedabdelmlak/TreeList.git

# Navigate to the project folder
cd TreeList

# For Windows
start index.html
# or double-click start.bat

# For Mac/Linux
open index.html
# or run ./start.sh
```

### Option 2: Use Online
Visit [TreeList on GitHub Pages](https://ahmedabdelmlak.github.io/TreeList/) to use it directly in your browser.

### Option 3: Download ZIP
1. Download the latest release from [Releases](https://github.com/ahmedabdelmlak/TreeList/releases)
2. Extract the ZIP file
3. Open `index.html` in your browser

## 🔧 Browser Compatibility

| Browser | Support | Notes |
|---------|---------|-------|
| Chrome | ✅ Full | Best performance |
| Firefox | ✅ Full | Full feature support |
| Safari | ✅ Full | iOS/macOS optimized |
| Edge | ✅ Full | Windows optimized |
| Mobile Browsers | ✅ Full | Touch optimized |

## �🚀 Recent Improvements

### Enhanced UI/UX
- ✅ Modern button grouping and improved layout
- ✅ Mobile-responsive design with touch optimization  
- ✅ Enhanced status bar with word count and connection status
- ✅ Focus mode for distraction-free writing
- ✅ Improved notification system with multi-line support

### New Export Options
- ✅ Markdown export with proper formatting
- ✅ Plain text export with hierarchical structure
- ✅ Enhanced graph export options
- ✅ Print-friendly styling

### Performance & Accessibility
- ✅ Performance monitoring and optimization
- ✅ Complete keyboard navigation system
- ✅ Screen reader support with ARIA labels
- ✅ High contrast and reduced motion support
- ✅ Debounced search and auto-save for better performance

### Developer Experience
- ✅ Modular code structure with utility functions
- ✅ Error handling improvements
- ✅ Performance metrics and debugging tools
- ✅ Comprehensive commenting and documentation

## 🤝 Contributing

We welcome contributions! Here's how you can help:

### 🐛 Bug Reports
- Use the [Issue Tracker](https://github.com/ahmedabdelmlak/TreeList/issues)
- Include browser version and steps to reproduce
- Attach screenshots if relevant

### 💡 Feature Requests
- Check existing [Issues](https://github.com/ahmedabdelmlak/TreeList/issues) first
- Describe the feature and its benefits
- Consider contributing the implementation

### 🔧 Development Setup
```bash
# Fork and clone your fork
git clone https://github.com/YOUR_USERNAME/TreeList.git
cd TreeList

# Make your changes and test in browser
open index.html

# Commit and push
git add .
git commit -m "Add: your feature description"
git push origin main
```

## 📄 License

This project is licensed under the MIT License.

## 🙏 Credits

- Inspired by Workflowy and modern note-taking apps
- Built with vanilla JavaScript for maximum compatibility
- Made by [Ahmed Abdelmlak](https://github.com/ahmedabdelmlak)

---

⭐ **Star this repo if you find it useful!**

## 📂 File Structure

```
workflowy-desktop/
├── index.html          # Main application
├── css/style.css       # Desktop styling
├── js/app.js          # Application logic
├── start.bat          # Windows launcher
├── start.sh           # Mac/Linux launcher
├── data/              # Your saved files go here
└── README.md          # This file
```

## 💡 Tips

- Use the status bar to see if you have unsaved changes (● = unsaved, ○ = saved)
- Files are automatically named with timestamps if you don't specify
- Keep your .json files in the `data/` folder for organization
- The app remembers your last session even if you don't save

## 🛠️ Customization

Edit `css/style.css` to change the appearance or `js/app.js` to modify functionality.

Enjoy your desktop note-taking experience! 📝✨
