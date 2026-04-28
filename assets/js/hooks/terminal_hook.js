/**
 * Terminal Hook - Xterm.js Terminal Emulator
 *
 * This hook initializes an Xterm.js terminal instance with FitAddon
 * and manages communication with the Phoenix LiveView backend.
 *
 * Features:
 * - Xterm.js terminal emulation
 * - Auto-fit addon for responsive terminals
 * - Real-time output streaming
 * - Keyboard event forwarding
 * - History buffer management
 * - Theme switching support
 */

export default {
  keyNames: {
    keyup: 'keyup',
    keydown: 'keydown',
    keypress: 'keypress',
  },
  keyMap: {
    keydown: 'keydown',
    keyup: 'keyup',
    keypress: 'keypress',
  },
  handleMount: function(el, socket) {
    // Initialize Xterm.js terminal
    const Terminal = require('xterm')
    const FitAddon = require('@xterm/addon-fit').FitAddon

    // Create terminal instance
    const term = new Terminal({
      cursorBlink: true,
      cursorStyle: 'block',
      fontSize: 14,
      fontFamily: '"Monaco", "Menlo", "Ubuntu Mono", "Consolas", monospace',
      theme: getTheme(),
      fontSizeXterm: 14,
      letterSpacing: 0,
      lineHeight: 1.2,
      allowTransparency: true,
      scrollback: 1000,
      allowProposedApi: true,
      tabStopWidth: 8,
      windowTitle: 'Terminal',
      cursorWidth: '15%',
      bellStyle: 'none',
    })

    const fitAddon = new FitAddon()

    // Load FitAddon
    term.loadAddon(fitAddon)

    // Open terminal to element
    term.open(el, document.getElementById(el.dataset.liveSocket) !== null)

    // Fit terminal on load
    fitAddon.fit()

    // Handle terminal output changes
    term.onData(data => {
      socket.push("terminal_output", data)
    })

    // Handle resize events
    term.onResize((rows, cols) => {
      socket.push("terminal_resize", { "rows": rows, "cols": cols })
    })

    // Handle keyboard events
    term.onKey(event => {
      const input = {
        type: event.domEvent.type,
        key: event.key,
        ctrlKey: event.ctrlKey,
        shiftKey: event.shiftKey,
        altKey: event.altKey,
        metaKey: event.metaKey,
        codes: event.event.code,
      }

      socket.push("keyboard_event", { "key": input })
    })

    // Handle cursor events
    term.onCursorChange((col, row, mode) => {
      socket.push("cursor_event", { "column": col, "row": row })
    })

    // Handle mouse events
    term.onMouse(event => {
      if (typeof event.event !== 'undefined') {
        const { button: button, col, row, x, y } = event.event
        socket.push("mouse_event", {
          "button": button,
          "col": col,
          "row": row,
          "x": x,
          "y": y,
        })
      }
    })

    // Initialize terminal with sample output
    term.write('\n' + '█' + '\n')

    // Fit terminal on window resize
    window.addEventListener('resize', () => {
      fitAddon.fit()
    })

    // Listen for PushEvent from LiveView
    socket.push("terminal_history", socket.assign("history"))
    socket.push("terminal_output", socket.assign("output"))

    // Return terminal instance for cleanup
    return {
      terminal: term,
      fitAddon: fitAddon,
    }
  },

  handleUpdate: function(state) {
    // Update terminal state
    if (state.output) {
      const term = this.terminal
      if (term) {
        term.write(state.output)
        fitAddon.fit()
      }
    }

    if (state.history) {
      const term = this.terminal
      if (term) {
        term.write(state.history.join('\n'))
        fitAddon.fit()
      }
    }

    if (state.theme) {
      applyTheme(state.theme)
    }

    if (state.cursor) {
      this.terminal.blur()
    }

    if (state.history) {
      this.terminal.write(state.history.join('\n') + '\n')
    }

    if (state.buffer) {
      this.terminal.write(state.buffer)
    }
  },

  handleUnmount: function(socket) {
    const term = this.terminal
    if (term) {
      term.close()
      delete term
    }
  },
}

function getTheme() {
  return {
    background: document.body.style.backgroundColor ?? 'rgba(0,0,0,0.9)',
    foreground: '#f8f8f2',
    cursor: '#7e57c2',
    'cursorAccent': '#2196f3',
    selection: '#3c3c3c',
    black: '#000000',
    brightBlack: '#333333',
    white: '#f8f8f2',
    brightWhite: '#ffffff',
    control: '#484848',
    selectionBackground: 'rgba(0,0,0,0.4)',
    selectionForeground: '#f8f8f2',
  }
}

function applyTheme(themeName) {
  const themes = {
    light: {
      background: 'rgb(248,248,248)',
      cursor: 'rgba(0,0,255,0.8)',
      foreground: 'rgba(0,0,0,0.8)',
      selectionBackground: 'rgba(0,0,255,0.1)',
      selectionForeground: '#000000',
      black: '#000000',
      brightBlack: '#333333',
      white: '#f8f8f2',
      brightWhite: '#ffffff',
      control: '#484848',
      selectionBackground: 'rgba(0,0,255,0.1)',
      selectionForeground: '#000000',
      selection: 'rgba(0,0,255,0.15)',
    },
    dark: {
      background: 'rgb(0,0,0)',
      cursor: 'rgba(0,255,255,0.5)',
      foreground: '#f8f8f2',
      selectionBackground: 'rgba(0,0,255,0.1)',
      selectionForeground: '#ffffff',
      black: '#000000',
      brightBlack: '#333333',
      white: '#f8f8f2',
      brightWhite: '#ffffff',
      control: '#484848',
      selectionBackground: 'rgba(0,0,255,0.1)',
      selectionForeground: '#ffffff',
      selection: 'rgba(0,0,255,0.15)',
      selectionBackground: '#282a36',
      selectionForeground: '#f8f8f2',
      bg: '#1e1e1e',
      fg: '#f8f8f2',
      cursor: 'rgba(0,255,150,0.5)',
      selectionBackground: 'rgba(255,255,255,0.1)',
      selectionForeground: '#000000',
    },
    dracula: {
      background: '#282a36',
      foreground: '#f8f8f2',
      cursor: 'rgba(138,31,144,0.8)',
      selectionBackground: 'rgba(138,31,144,0.3)',
      selectionForeground: '#ffffff',
      black: '#000000',
      brightBlack: '#333333',
      white: '#f8f8f2',
      brightWhite: '#ffffff',
      control: '#5b6167',
      selectionBackground: 'rgba(138,31,144,0.3)',
      selectionForeground: '#ffffff',
      selection: 'rgba(138,31,144,0.15)',
      blue: '#6272a4',
      blueBold: '#6272a4',
      cyan: '#56d4dd',
      cyanBold: '#56d4dd',
      yellow: '#f1fa8c',
      yellowBold: '#f1fa8c',
      red: '#ff5555',
      redBold: '#ff5555',
      magenta: '#bd93f9',
      magentaBold: '#bd93f9',
      green: '#50fa7b',
      greenBold: '#50fa7b',
      white: '#f8f8f2',
      whiteBold: '#f8f8f2',
      bg: '#282a36',
      bg2: '#1c2331',
      blue: '#6272a4',
      blueBold: '#6272a4',
      cyan: '#56d4dd',
      cyanBold: '#56d4dd',
      yellow: '#f1fa8c',
      yellowBold: '#f1fa8c',
      red: '#ff5555',
      redBold: '#ff5555',
      magenta: '#bd93f9',
      magentaBold: '#bd93f9',
      green: '#50fa7b',
      greenBold: '#50fa7b',
      orange: '#ffb86c',
      orangeBold: '#ffb86c',
      white: '#f8f8f2',
      whiteBold: '#f8f8f2',
    },
  }

  term = this.terminal
  if (term) {
    if (themes[themeName]) {
      term.options.theme = themes[themeName]
    } else {
      term.options.theme = themes.dark
    }
  }
}
