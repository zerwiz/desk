# 🚀 DESK Application Startup Guide

## 🎯 Quick Start

### Prerequisites Checklist

```bash
# Check all prerequisites
cd /home/zerwiz/CodeP/desk

# 1. Create missing directories
mkdir -p test priv/static lib/my_app_web/templates

# 2. Create minimal required files
touch test/test_helper.exs
touch priv/static/robots.txt priv/static/manifest.json

# 3. Verify everything is in place
ls -la test/
ls -la priv/static/
```

---

## 📦 Step-by-Step Startup

### Step 1: Setup Environment (5 minutes)

```bash
cd /home/zerwiz/CodeP/desk

# Ensure all directories exist
mkdir -p test priv/static lib/my_app_web/templates

# Create minimal test file
cat > test/test_helper.exs << 'EOF'
ExUnit.start()
Mix.Test.TrapExit.run(:test_helper)
EOF

# Create static files
touch priv/static/robots.txt priv/static/manifest.json
```

### Step 2: Install Dependencies (2-4 minutes)

```bash
# Fetch dependencies
mix deps.get

# Verify dependencies
mix dependency
```

### Step 3: Compile Application (1-2 minutes)

```bash
# Compile the application
mix compile

# Check for compilation warnings
mix compile --warnings-as-errors
```

### Step 4: Start the Application

```bash
# Development mode (recommended)
mix phx.server

# Or use just task
just start  # if available
```

### Step 5: Access the Application

```bash
# Open browser to access application
# Default: http://localhost:4000
# Phoenix LiveView will auto-reload on changes
```

---

## 🚨 Common Issues & Solutions

### Issue: "No test directory found"
```bash
Solution:
mkdir -p test
touch test/test_helper.exs
mix deps.get
mix compile
```

### Issue: "No static directory found"
```bash
Solution:
mkdir -p priv/static
touch priv/static/robots.txt priv/static/manifest.json
```

### Issue: "Port 4000 in use"
```bash
Solution:
# Check what's using port 4000
lsof -i :4000

# Kill process or change port
mix phx.server --port 4001
```

### Issue: "Dependencies not installed"
```bash
Solution:
mix deps.get
mix compile
```

---

## 🎯 Expected Output on Success

```
Compiling 41 files
===> Compiling agent.ex
===> Compiling chat.ex
...
[info] Application desk exited with reason: started and no process registered

=> Server started on port 4000
=> LiveView pages accessible at:
   - http://localhost:4000
   - WebSockets available at: /ws
```

---

## 🔍 Monitoring the Application

### Check if running
```bash
# Check if Phoenix is running
pgrep -f mix phx.server

# Check port
netstat -tlnp | grep 4000
```

### View logs
```bash
# Live server logs
mix phx.server | grep -i error

# Or redirect to file
mix phx.server > logs/server.log 2>&1
```

### Access health check
```bash
# Check application status
curl http://localhost:4000/

# Check LiveView endpoints
curl http://localhost:4000/chat
```

---

## 🔐 Security Checklist

- [ ] Set `config/prod.secret.exs` (not committed)
- [ ] Configure `config/runtime.exs` for production
- [ ] Enable HTTPS in production
- [ ] Set proper CORS policies
- [ ] Configure database pool

---

## 🎓 Next Steps After Startup

1. **Verify LiveView pages load:**
   - http://localhost:4000
   - http://localhost:4000/chat
   - http://localhost:4000/terminal

2. **Check Phoenix router:**
   - Inspect routes in `lib/my_app_web/router.ex`
   - Verify all endpoints registered

3. **Monitor logs:**
   - Watch for errors during compilation
   - Check for runtime warnings
   - Verify WebSocket connections

---

## 📞 Emergency Procedures

### If application crashes:
```bash
# Check logs
tail -f logs/server.log

# Restart
mix phx.server

# Run in background
nohup mix phx.server > logs/server.log 2>&1 &
```

### If dependencies fail:
```bash
mix clean
mix deps.clean deps
mix deps.get
mix compile
```

### If port issues:
```bash
# Find process using port 4000
fuser -k 4000/tcp

# Or run on different port
mix phx.server --port 4001
```

---

**Status:** 🟢 **READY FOR TESTING**

**Location:** `/home/zerwiz/CodeP/desk/docs/STARTUP_GUIDE.md`
