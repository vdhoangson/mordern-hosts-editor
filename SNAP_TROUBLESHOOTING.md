# Snap Package - Troubleshooting Guide

## Common Issues and Solutions

### 1. Mesa/GPU Driver Errors

**Symptoms:**

```
MESA-LOADER: failed to open iris
MESA-LOADER: failed to open swrast
```

**Solution:**
Ứng dụng đã được cấu hình để chạy với `--no-sandbox` và `--disable-gpu-sandbox` flags. Nếu vẫn gặp lỗi, thử:

```bash
# Run with software rendering
snap run modern-hosts-editor --disable-gpu
```

### 2. Wayland Display Errors

**Symptoms:**

```
Failed to connect to Wayland display
Failed to initialize Wayland platform
```

**Solution:**
Snap đã được cấu hình để force X11 backend. Nếu vẫn gặp lỗi:

```bash
# Ensure X11 is available
echo $DISPLAY

# If empty, you may need to install X11
sudo apt install xorg

# Run app with X11 explicitly
DISPLAY=:0 snap run modern-hosts-editor
```

### 3. Segmentation Fault

**Symptoms:**

```
segmentation fault (core dumped)
```

**Solutions:**

#### Option 1: Install with devmode (less secure)

```bash
sudo snap install modern-hosts-editor --devmode
```

#### Option 2: Connect additional interfaces

```bash
sudo snap connect modern-hosts-editor:browser-support
sudo snap connect modern-hosts-editor:network-bind
sudo snap connect modern-hosts-editor:gsettings
```

#### Option 3: Use AppImage instead

```bash
# Download AppImage from releases
chmod +x modern-hosts-editor-*.AppImage
./modern-hosts-editor-*.AppImage
```

### 4. Permission Issues

**Symptoms:**

- Cannot read/write hosts file
- Cannot access system directories

**Solution:**

```bash
# Connect home interface
sudo snap connect modern-hosts-editor:home

# For system files access, app uses sudo-prompt
# Make sure pkexec or gksudo is installed
sudo apt install policykit-1
```

## Building the Snap

### Prerequisites

```bash
sudo snap install snapcraft --classic
```

### Build Process

1. **Build the Electron app first:**

   ```bash
   npm run build:renderer
   npm run builder -- --linux dir
   ```

   This creates `release/linux-unpacked/` directory

2. **Build the snap:**

   ```bash
   snapcraft
   ```

3. **Install locally:**
   ```bash
   sudo snap install modern-hosts-editor_*.snap --dangerous
   ```

### Clean Build

```bash
snapcraft clean
rm -rf *.snap
npm run build:renderer
npm run builder -- --linux dir
snapcraft
```

## Snap Configuration

### Environment Variables

The snap sets these environment variables:

- `DISABLE_WAYLAND=1` - Force X11 backend
- `GDK_BACKEND=x11` - GTK X11 backend
- `ELECTRON_ENABLE_LOGGING=1` - Enable logging

### Electron Flags

The wrapper script adds these flags:

- `--no-sandbox` - Disable sandbox (required for Snap)
- `--disable-gpu-sandbox` - Disable GPU sandbox
- `--disable-setuid-sandbox` - Disable setuid sandbox
- `--use-gl=desktop` - Use desktop OpenGL
- `--ozone-platform=x11` - Force X11 on Wayland sessions

### Plugs (Permissions)

- `desktop` - Desktop integration
- `desktop-legacy` - Legacy desktop support
- `wayland` - Wayland display (fallback)
- `x11` - X11 display
- `opengl` - OpenGL/GPU access
- `network` - Network access (for auto-update)
- `home` - Home directory access
- `unity7` - Unity 7 desktop integration
- `browser-support` - Browser features support
- `network-bind` - Network binding
- `gsettings` - Settings access

## Alternative: Use AppImage

If Snap continues to have issues, use AppImage instead:

```bash
# Download from releases
wget https://github.com/vdhoangson/electron-vue-hosts-editor/releases/latest/download/modern-hosts-editor.AppImage

# Make executable
chmod +x modern-hosts-editor.AppImage

# Run
./modern-hosts-editor.AppImage
```

AppImage advantages:

- No sandboxing issues
- Direct hardware access
- Better GPU support
- No permission issues

## Debug Mode

Run in debug mode to see detailed logs:

```bash
SNAP_DESKTOP_DEBUG=1 snap run modern-hosts-editor
```

Check logs:

```bash
# Snap logs
sudo journalctl -u snapd -f

# Application logs
~/.config/modern-hosts-editor/logs/main.log
```

## Recommended Distribution Methods

For Linux users, we recommend this priority:

1. **AppImage** (Recommended) - Universal, no sandboxing issues
2. **Deb Package** - Native Debian/Ubuntu support
3. **RPM Package** - Native Fedora/RedHat support
4. **Snap** - If above options don't work

## Known Limitations

- Snap sandboxing may cause GPU/graphics issues on some systems
- Wayland support is limited, X11 is required
- Some systems may need devmode for full functionality

## Getting Help

If issues persist:

1. Check logs: `~/.config/modern-hosts-editor/logs/`
2. Run with debug: `SNAP_DESKTOP_DEBUG=1 snap run modern-hosts-editor`
3. Try AppImage version instead
4. Report issue: https://github.com/vdhoangson/electron-vue-hosts-editor/issues
