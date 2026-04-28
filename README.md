# Desk

A powerful, cross-platform document management application built with Elixir, designed to work seamlessly as a desktop app or cloud service. This project combines the best of native performance with modern web technologies.

## 🌟 Features

- **Desktop & Cloud Hybrid**: Works as a native desktop application or cloud-deployed SaaS
- **Real-Time File Browser**: Zed-style performance with Phoenix Streams and flattened state
- **Ash Framework Domain Modeling**: Declarative resource management with polymorphic data layers
- **Native Performance**: Uses OS-native webviews instead of Chromium
- **Direct File Access**: Native Erlang file system integration
- **Persistent Sessions**: Agent-based workflows with local state management

## 🛠️ Tech Stack

### Backend & Core
- **Elixir** - Functional programming language
- **Ash Framework** - Declarative resource modeling and ORM
- **Phoenix LiveView** - Real-time reactive UI

### Database & Storage
- **AshSQLite** - Local SQLite database
- **AshPostgres** - Cloud PostgreSQL support
- **S3 Object Storage** - Cloud file backup support

### Desktop & Deployment
- **Burrito** - Elixir/Phoenix bundler (replaces Electron)
- **Native WebViews** - WebView2 (Windows), WebKit (macOS)
- **Erlang File System** - Direct OS file access

### Frontend
- **Tailwind CSS** - Utility-first styling
- **JavaScript Hooks** - Client-side state management
- **Phoenix Streams** - Efficient DOM manipulation

## 📦 Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      UI LAYER                                 │
│  Phoenix LiveView | Tailwind | JS Hooks                      │
├─────────────────────────────────────────────────────────────┤
│              BUSINESS LOGIC LAYER                             │
│         Ash Framework | Domain Resources                      │
├─────────────────────────────────────────────────────────────┤
│                DATA ABSTRACTION LAYER                         │
│    AshSQLite | AshPostgres | S3 (polymorphic)                │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Project Structure

```
my_project/
├── .pi/                    # AGENT LAYER: Agentic workflows & session logic
│   ├── .sessions/          # Persistent session state for agents
│   ├── skills/             # Custom Ash/Elixir tools
│   └── agent.json          # Agent configuration
│
├── assets/                 # PHOENIX UI LAYER
│   ├── js/
│   │   ├── hooks/          # JS Hooks (e.g., FileTreeHook)
│   │   └── app.js          # Entry point for Phoenix/LiveView
│   └── css/                # Tailwind / Custom styles
│
├── desktop/                # NATIVE WRAPPER LAYER
│   ├── build.exs           # Burrito build configuration
│   ├── desktop_app.ex      # Wrapper logic (Native Window/System Tray)
│   └── icon.png            # App icons for macOS/Windows/Linux
│
├── lib/                    # BUSINESS LOGIC & UI LAYER
│   ├── my_app/             # CORE: Domain Logic (Ash Framework)
│   │   ├── file_explorer/  # Domain: File System Logic
│   │   │   ├── resources/  # Ash Resources (File, Folder, Metadata)
│   │   │   └── domain.ex   # The logic API for file operations
│   │   └── application.ex  # Supervision tree
│   │
│   └── my_app_web/         # UI: Phoenix / LiveView
│       ├── live/           # Feature-based pages
│       │   └── file_browser/
│       ├── components/     # Reusable UI elements
│       └── router.ex
│
├── priv/                   # STATIC ASSETS / DB
├── config/                 # Environment configs
├── mix.exs                 # Dependencies
└── README.md
```

## 💻 Core Implementation Details

### Ash Resource Example (FileItem)

```elixir
defmodule MyApp.FileExplorer.FileItem do
  use Ash.Resource,
    data_layer: Application.compile_env(:my_app, :data_layer)

  attributes do
    uuid_primary_key :id
    attribute :name, :string, allow_nil?: false
    attribute :type, :atom, constraints: [one_of: [:file, :folder]], default: :file
    attribute :path, :string # Actual OS path
    attribute :depth, :integer
    attribute :is_expanded, :boolean, default: false
  end

  actions do
    defaults [:read, :create, :update, :destroy]
    
    update :toggle_expand do
      change set_attribute(:is_expanded, expr(not is_expanded))
    end
  end
end
```

### Phoenix Streams for File Tree

```elixir
# Assets/js/hooks/FileTreeHook.js
// Client-side state management for flattened tree
// Handles selection, keyboard navigation, and DOM patches
```

### Desktop Wrapper Logic

```elixir
# desktop/desktop_app.ex
defmodule MyApp.Desktop.App do
  use MyApp.Web, :html

  # Wrapper logic for native window/System Tray
  # Initializes WebView, sets up system tray icons
end
```

## 🔄 Storage Abstraction Strategy

| Component        | Local Mode (Desktop)     | Cloud Mode (VPS/SaaS)   |
|------------------|--------------------------|-------------------------|
| **Database**     | AshSQLite                | AshPostgres             |
| **File Storage** | Local Disk               | S3 / Object Storage     |
| **Discovery**    | file_system (Native)     | DB Polling / Webhooks   |

This design allows the same business logic to work across both deployment modes seamlessly.

## 🚀 Development Workflow

### Getting Started

1. **Install Dependencies**
   ```bash
   mix deps.get
   ```

2. **Run in Development**
   ```bash
   mix phx.server
   ```

3. **Build Desktop App**
   ```bash
   mix burrito.build
   ```

### Environment Configuration

```elixir
# config/config.exs
config :my_app, :data_layer,
  local: AshSQLite,
  cloud: AshPostgres

# Switch with:
# MIX_ENV=production mix deps.get
```

## 📦 Packaging & Distribution

### Build Process

1. **Development**: Standard `mix phx.server`
2. **Production Build**: `mix burrito.build`
3. **Release**: Cross-platform binary generation

### Auto-Launch

On first execution, the app automatically:
- Opens the native WebView window
- Restores previous session from `.sessions/`
- Checks for updates via manifest comparison

### Updates System

The app implements a simple update checker that:
1. Queries the manifest on your cloud server
2. Compares current version with latest
3. Notifies user of available updates

## 🧪 Testing

```bash
# Run tests
mix test

# Run with coverage
mix test --cover
```

## 🔮 Future Improvements

- [ ] Add system tray integration for quick actions
- [ ] Implement drag-and-drop file operations
- [ ] Add search with fuzzy matching
- [ ] Create cloud sync daemon
- [ ] Build CLI tool for automation
- [ ] Add keyboard shortcuts documentation

## 📝 License

This project is open source and available for commercial use.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

Built with ❤️ using Elixir, Phoenix, Ash, and Burrito.