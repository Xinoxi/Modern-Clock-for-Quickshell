<h1 align="center">Modern Clock for Quickshell</h1>

<p align="center">
  <img src="/image/IMG_6426.PNG" width="750" alt="Modern Clock Widget Demo"/>
</p>

<p align="center">
  ✨ Lightweight clock widget for Quickshell.<br>
  Displays day, date and time with modern fonts and beautiful drop shadow.<br>
  Super easy to configure — just edit <code>Settings.qml</code> to set position ⏰.<br>
</p>

---

<h2 align="center">Choose the font you want to use</h2>
<h4 align="center">
Anurati.otf | BEYNO.otf | Azedo-Bold.otf | Elianto-Regular.otf<br>
InstrumentSerif-Regular.ttf | Poppins.ttf | VarelaRound-Regular.ttf | Lato-Italic.ttf
</h4>
<h1 align="center">Features ✨</h1>

- Modern minimalist design with clean fonts
- Real-time day, date and time display
- Fully customizable position and style
- Plug-and-play for popular Wayland compositors

Edit only `~/.config/quickshell/Settings.qml` to customize the clock.

- Set `topFont` (weekday) and `bottomFont` (date and time) to filenames from `assets/fonts/`.
- Use `textColor: "#ffffff"` for white text and `shadowColor: "#55000000"` for translucent black shadows. Set `shadowColor` to `"transparent"` to hide them.
- Adjust `shadowX` and `shadowY` for the date and time, and `weekdayShadowX` and `weekdayShadowY` for the weekday.
- Adjust font sizes, line and letter spacing, screen anchors and margins in the same file.

## Interactive Layout Editor

With the clock running, open the editor from a terminal:

```bash
qs ipc call clock edit
```

Drag inside the frame with the left mouse button to move the clock. Drag any corner to resize it proportionally. The grid is a visual guide only.

- **Cancel** discards your changes and exits.
- **Reset** previews the position, margins and original size from `Settings.qml`. Choose **Done** to clear the saved override.
- **Done** saves the layout and exits. The clock returns to the background and lets clicks pass through.

Quickshell stores the scale and relative position in `clock-layout.json` under `Quickshell.stateDir`. The layout adapts to the available screen space. Editing never rewrites `Settings.qml`.

In the **Editor** section of `Settings.qml`:

- Set `editorEnabled` to `false` to disable editing or `restoreSavedLayout` to `false` to ignore saved layouts at startup.
- Use `showEditGrid`, `gridSpacing` (pixels) and `gridOpacity` (0–1) to customize the grid.
- Set `editorAccentColor` for the frame, handles and Done button.
- Set `minScale` and `maxScale` relative to the original size (1.0). The clock always scales down to fit the screen.

## 📦 Installation

1. Clone the repository
```bash
git clone https://github.com/Xinoxi/Modern-Clock-for-Quickshell.git
```
2. Create Quickshell config folder if you do not have
```bash
mkdir -p ~/.config/quickshell
```

3. Copy widget files
```bash
cd Modern-Clock-for-Quickshell
cp -r components assets shell.qml Settings.qml ~/.config/quickshell/
```

4. Run
```bash
quickshell
```
---
<h2 align="center"> Preview of all themes :chart_with_upwards_trend:</h2>

<table align="center">
  <tr>
    <td><img src="/image/2026-04-15-235145_hyprshot.png" width="300"/></td>
    <td><img src="/image/2026-04-15-235210_hyprshot.png" width="300"/></td>
    <td><img src="/image/IMG_6426.PNG" width="300"/></td>
  </tr>
  <tr>
    <td><img src="/image/2026-04-15-235400_hyprshot.png" width="300"/></td>
    <td><img src="/image/IMG_6423.PNG" width="300"/></td>
    <td><img src="/image/IMG_6424.PNG" width="300"/></td>
  </tr>
</table>

<h3 align="center"> Wallpaper you can download on folder "Wallpaper"</h3>
