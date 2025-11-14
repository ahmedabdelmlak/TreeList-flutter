# TreeList Documentation

## 📚 User Guide

### Getting Started
1. **First Launch**: Open `index.html` in your browser
2. **Create Notes**: Click "Add Chapter" or use `Ctrl+N`
3. **Organize**: Use ➕ to add sub-notes, arrows to collapse
4. **Save Work**: Use `Ctrl+S` or auto-save handles it

### Keyboard Shortcuts
- `Ctrl+N` - New file
- `Ctrl+O` - Open file  
- `Ctrl+S` - Save file
- `Ctrl+F` - Search
- `F11` - Focus mode
- `Tab` - Navigate notes
- `Ctrl+Enter` - Add note
- `Alt+E/C` - Expand/Collapse all

### Features Overview

#### File Management
- Save as JSON for sharing
- Export to Markdown/Text
- Auto-save to browser storage
- Import from other formats

#### Organization
- Hierarchical note structure
- Drag and drop (coming soon)
- Search and filter
- Tagging system (coming soon)

#### Accessibility
- Full keyboard navigation
- Screen reader support
- High contrast mode
- Touch optimization

## 🛠️ Developer Guide

### Project Structure
```
TreeList/
├── index.html          # Main application
├── css/
│   ├── style.css       # Main styles
│   └── responsive.css  # Mobile styles
├── js/
│   ├── app.js          # Main application logic
│   └── utils.js        # Utility functions
├── data/               # Sample data files
├── docs/               # Documentation
└── README.md           # Project overview
```

### Key Components
- **SuperListDesktop**: Main application class
- **KeyboardNavigationManager**: Handles keyboard shortcuts
- **PerformanceMonitor**: Tracks application performance
- **AccessibilityManager**: Ensures WCAG compliance

### Adding Features
1. Plan the feature in `js/app.js`
2. Add UI elements in `index.html`
3. Style in `css/style.css`
4. Test across browsers
5. Update documentation

### Performance Tips
- Use `debounce` for search and input
- Monitor render times with built-in metrics
- Lazy load large note lists
- Optimize for mobile devices

## 🔧 Troubleshooting

### Common Issues

**Q: Notes not saving**
A: Check browser storage permissions and available space

**Q: Slow performance with many notes**
A: Use search to filter, consider breaking into multiple files

**Q: Mobile layout issues**
A: Clear browser cache, ensure latest version

**Q: Keyboard shortcuts not working**
A: Check if another application is intercepting shortcuts

### Browser Support
- Chrome 90+ ✅
- Firefox 88+ ✅
- Safari 14+ ✅
- Edge 90+ ✅

### Reporting Issues
1. Check existing issues on GitHub
2. Include browser version and OS
3. Provide steps to reproduce
4. Attach screenshots if helpful

## 🚀 Roadmap

### v2.1 (Planned)
- [ ] Templates system
- [ ] Rich text formatting
- [ ] Cloud sync integration
- [ ] Advanced search filters

### v2.2 (Future)
- [ ] Real-time collaboration
- [ ] Plugin system
- [ ] Advanced theming
- [ ] Import/export improvements

### Long Term
- [ ] Mobile apps
- [ ] Desktop electron app
- [ ] API for integrations
- [ ] Team features
