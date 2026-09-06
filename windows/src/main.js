const { app, BrowserWindow, Tray, Menu, screen, globalShortcut, ipcMain, shell, clipboard, Notification } = require('electron');
const path = require('path');
const fs = require('fs');
const CleanerEngineWin = require('./cleanerEngineWin');
const prayerEngine = require('./prayerTimesWin');

let mainWindow = null;
let tray = null;
const engine = new CleanerEngineWin();

// Preferences storage
const prefsPath = path.join(app.getPath('userData'), 'niqaa-settings.json');

function loadPreferences() {
  const defaultPrefs = {
    language: 'ar',
    dhikrEnabled: true,
    dhikrInterval: 5,
    dhikrMode: 'both',
    dhikrReminderEnabled: true,
    dhikrReminderMinutes: 5,
    dhikrSoundEnabled: false,
    showMenuBarSpace: true,
    globalHotkeyEnabled: true,
    autoScanAtLaunch: false,
    cleanupPreference: 'moveToTrash',
    exclusions: [],
    history: [],
    lowDiskAlert: true,
    dhikrSchedule: 'timeOfDay',
    prayerTimesEnabled: false,
    prayerCity: 'riyadh',
    prayerReminderEnabled: false
  };

  try {
    if (fs.existsSync(prefsPath)) {
      const data = fs.readFileSync(prefsPath, 'utf8');
      return { ...defaultPrefs, ...JSON.parse(data) };
    }
  } catch (err) {
    console.error('Failed to load preferences:', err);
  }
  return defaultPrefs;
}

function savePreferences(newPrefs) {
  try {
    fs.mkdirSync(path.dirname(prefsPath), { recursive: true });
    fs.writeFileSync(prefsPath, JSON.stringify(newPrefs, null, 2), 'utf8');
  } catch (err) {
    console.error('Failed to save preferences:', err);
  }
}

let currentPrefs = loadPreferences();

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 460,
    height: 640,
    show: false,
    frame: false,
    resizable: false,
    skipTaskbar: true,
    alwaysOnTop: true,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      nodeIntegration: false,
      contextIsolation: true
    }
  });

  mainWindow.loadFile(path.join(__dirname, 'ui', 'index.html'));

  mainWindow.on('blur', () => {
    // Hide popover on click-away like macOS NSPopover
    if (!mainWindow.webContents.isDevToolsOpened()) {
      mainWindow.hide();
    }
  });
}

function positionWindow() {
  if (!mainWindow || !tray) return;

  const trayBounds = tray.getBounds();
  const primaryDisplay = screen.getPrimaryDisplay();
  const workArea = primaryDisplay.workArea;

  const windowBounds = mainWindow.getBounds();

  let x = Math.round(trayBounds.x + (trayBounds.width / 2) - (windowBounds.width / 2));
  let y = Math.round(trayBounds.y - windowBounds.height - 8);

  // If tray is at the bottom (standard Windows)
  if (trayBounds.y === 0 || y < workArea.y) {
    // Tray is at bottom or coordinates are 0
    x = workArea.x + workArea.width - windowBounds.width - 12;
    y = workArea.y + workArea.height - windowBounds.height - 8;
  }

  // Ensure window stays within screen bounds
  if (x + windowBounds.width > workArea.x + workArea.width) {
    x = workArea.x + workArea.width - windowBounds.width - 12;
  }
  if (x < workArea.x) {
    x = workArea.x + 12;
  }

  mainWindow.setPosition(x, y, false);
}

function toggleWindow() {
  if (!mainWindow) return;
  if (mainWindow.isVisible()) {
    mainWindow.hide();
  } else {
    positionWindow();
    mainWindow.show();
    mainWindow.focus();
  }
}

function formatBytes(bytes) {
  if (bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(1)) + ' ' + sizes[i];
}

function updateTrayTooltip() {
  if (!tray) return;
  const space = engine.getAvailableDiskSpace();
  const label = currentPrefs.language === 'ar' ? 'المتوفر: ' : 'Available: ';
  tray.setToolTip(`نقاء | Niqaa (${label}${formatBytes(space)})`);
}

function createTray() {
  const iconPath = path.join(__dirname, 'assets', 'tray-icon.png');
  tray = new Tray(iconPath);
  updateTrayTooltip();

  const contextMenu = Menu.buildFromTemplate([
    {
      label: currentPrefs.language === 'ar' ? 'فتح نقاء' : 'Open Niqaa',
      click: () => toggleWindow()
    },
    {
      label: currentPrefs.language === 'ar' ? 'فحص سريع' : 'Quick Scan',
      click: () => {
        toggleWindow();
        mainWindow.webContents.send('trigger-scan');
      }
    },
    { type: 'separator' },
    {
      label: currentPrefs.language === 'ar' ? 'خروج' : 'Quit',
      click: () => app.quit()
    }
  ]);

  tray.setContextMenu(contextMenu);
  tray.on('click', () => {
    toggleWindow();
  });
}

function registerHotkey() {
  globalShortcut.unregisterAll();
  if (currentPrefs.globalHotkeyEnabled) {
    globalShortcut.register('CommandOrControl+Shift+N', () => {
      toggleWindow();
    });
  }
}

// Low disk space check (every 15 minutes)
function startDiskMonitor() {
  setInterval(() => {
    if (!currentPrefs.lowDiskAlert) return;
    const space = engine.getAvailableDiskSpace();
    const threshold = 15 * 1024 * 1024 * 1024; // 15 GB
    if (space < threshold) {
      if (Notification.isSupported()) {
        new Notification({
          title: currentPrefs.language === 'ar' ? 'نقاء - تنبيه مساحة' : 'Niqaa - Low Disk Space',
          body: currentPrefs.language === 'ar'
            ? `المساحة الحرة أقل من 15 جيجا (${formatBytes(space)}). اضغط هنا لإجراء تنظيف سريع.`
            : `Free disk space is below 15 GB (${formatBytes(space)}). Click here for a quick clean.`,
          silent: !currentPrefs.dhikrSoundEnabled
        }).show();
      }
    }
  }, 15 * 60 * 1000);
}

// App lifecycle
app.whenReady().then(() => {
  createWindow();
  createTray();
  registerHotkey();
  startDiskMonitor();

  // Update space every 60 seconds
  setInterval(updateTrayTooltip, 60000);
});

app.on('will-quit', () => {
  globalShortcut.unregisterAll();
});

// IPC Handlers
ipcMain.handle('cleaner:scan', async (event, exclusions) => {
  const exclSet = new Set(exclusions || []);
  return engine.scanAll(exclSet);
});

ipcMain.handle('cleaner:clean', async (event, categories, exclusions, preference) => {
  const exclSet = new Set(exclusions || []);
  const summary = engine.clean(categories, exclSet, preference);
  updateTrayTooltip();
  return summary;
});

ipcMain.handle('cleaner:preview', async (event, category, exclusions) => {
  const exclSet = new Set(exclusions || []);
  return engine.getPreviewItems(category, exclSet);
});

ipcMain.handle('cleaner:largeFiles', async () => {
  return engine.scanLargeFiles();
});

ipcMain.handle('cleaner:diskSpace', async () => {
  return engine.getAvailableDiskSpace();
});

ipcMain.handle('cleaner:getRAM', async () => {
  return engine.getRAMUsage();
});

ipcMain.handle('cleaner:optimizeRAM', async () => {
  return engine.optimizeRAM();
});

ipcMain.handle('prayer:getTimes', async (event, cityId) => {
  return prayerEngine.getNextPrayer(cityId || currentPrefs.prayerCity);
});

ipcMain.handle('shell:reveal', async (event, filePath) => {
  if (fs.existsSync(filePath)) {
    shell.showItemInFolder(filePath);
    return true;
  }
  return false;
});

ipcMain.handle('shell:openRecycleBin', async () => {
  if (process.platform === 'win32') {
    shell.openPath('shell:RecycleBinFolder');
  }
  return true;
});

ipcMain.handle('clipboard:write', async (event, text) => {
  clipboard.writeText(text);
  return true;
});

ipcMain.handle('prefs:get', async () => {
  currentPrefs = loadPreferences();
  return currentPrefs;
});

ipcMain.handle('prefs:save', async (event, newPrefs) => {
  currentPrefs = { ...currentPrefs, ...newPrefs };
  savePreferences(currentPrefs);
  registerHotkey();
  updateTrayTooltip();
  return true;
});

ipcMain.handle('notify:send', async (event, title, body) => {
  if (Notification.isSupported()) {
    new Notification({
      title,
      body,
      silent: !currentPrefs.dhikrSoundEnabled
    }).show();
  }
  return true;
});

ipcMain.handle('window:close', async () => {
  if (mainWindow) mainWindow.hide();
});

ipcMain.handle('app:quit', async () => {
  app.quit();
});
