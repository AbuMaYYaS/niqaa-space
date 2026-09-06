const fs = require('fs');
const path = require('path');
const os = require('os');
const { execSync, exec } = require('child_process');

class CleanerEngineWin {
  constructor() {
    this.userHome = os.homedir();
    this.localAppData = process.env.LOCALAPPDATA || path.join(this.userHome, 'AppData', 'Local');
    this.appData = process.env.APPDATA || path.join(this.userHome, 'AppData', 'Roaming');
    this.tempDir = os.tmpdir();
    this.winDir = process.env.WINDIR || 'C:\\Windows';
  }

  getCategories() {
    const categories = [
      {
        id: 'userCaches',
        titleKey: 'category.userCaches.title',
        subtitleKey: 'category.userCaches.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'Temp'),
          path.join(this.localAppData, 'Microsoft', 'Windows', 'INetCache')
        ],
        blockedProcesses: []
      },
      {
        id: 'temporary',
        titleKey: 'category.temporary.title',
        subtitleKey: 'category.temporary.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          this.tempDir,
          path.join(this.winDir, 'Temp')
        ],
        blockedProcesses: []
      },
      {
        id: 'logs',
        titleKey: 'category.logs.title',
        subtitleKey: 'category.logs.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'Microsoft', 'Windows', 'Logs'),
          path.join(this.winDir, 'Logs')
        ],
        blockedProcesses: []
      },
      {
        id: 'appStore',
        titleKey: 'category.appStore.title',
        subtitleKey: 'category.appStore.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'Packages', 'Microsoft.WindowsStore_8wekyb3d8bbwe', 'LocalCache'),
          path.join(this.localAppData, 'Packages', 'Microsoft.WindowsStore_8wekyb3d8bbwe', 'AC', 'INetCache')
        ],
        blockedProcesses: []
      },
      {
        id: 'chromeCache',
        titleKey: 'category.chromeCache.title',
        subtitleKey: 'category.chromeCache.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'Google', 'Chrome', 'User Data', 'Default', 'Cache'),
          path.join(this.localAppData, 'Google', 'Chrome', 'User Data', 'Default', 'Code Cache'),
          path.join(this.localAppData, 'Google', 'Chrome', 'User Data', 'Default', 'GPUCache')
        ],
        blockedProcesses: ['chrome.exe']
      },
      {
        id: 'edgeCache',
        titleKey: 'category.edgeCache.title',
        subtitleKey: 'category.edgeCache.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'Microsoft', 'Edge', 'User Data', 'Default', 'Cache'),
          path.join(this.localAppData, 'Microsoft', 'Edge', 'User Data', 'Default', 'Code Cache'),
          path.join(this.localAppData, 'Microsoft', 'Edge', 'User Data', 'Default', 'GPUCache')
        ],
        blockedProcesses: ['msedge.exe']
      },
      {
        id: 'otherBrowsers',
        titleKey: 'category.otherBrowsers.title',
        subtitleKey: 'category.otherBrowsers.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'BraveSoftware', 'Brave-Browser', 'User Data', 'Default', 'Cache'),
          path.join(this.localAppData, 'Mozilla', 'Firefox', 'Profiles')
        ],
        blockedProcesses: ['brave.exe', 'firefox.exe']
      },
      {
        id: 'crashReports',
        titleKey: 'category.crashReports.title',
        subtitleKey: 'category.crashReports.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.localAppData, 'CrashDumps'),
          path.join(this.winDir, 'Minidump')
        ],
        blockedProcesses: []
      },
      {
        id: 'prefetch',
        titleKey: 'category.prefetch.title',
        subtitleKey: 'category.prefetch.subtitle',
        defaultSelected: false,
        safety: 'safe',
        roots: [
          path.join(this.winDir, 'Prefetch')
        ],
        blockedProcesses: []
      },
      {
        id: 'developerCaches',
        titleKey: 'category.developerCaches.title',
        subtitleKey: 'category.developerCaches.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.appData, 'npm-cache'),
          path.join(this.localAppData, 'pip', 'cache'),
          path.join(this.userHome, '.gradle', 'caches'),
          path.join(this.userHome, '.m2', 'repository'),
          path.join(this.userHome, '.nuget', 'packages')
        ],
        blockedProcesses: []
      },
      {
        id: 'dockerCache',
        titleKey: 'category.dockerCache.title',
        subtitleKey: 'category.dockerCache.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.userHome, '.docker', 'buildx', 'activity'),
          path.join(this.userHome, '.docker', 'cache')
        ],
        blockedProcesses: []
      },
      {
        id: 'creativeCache',
        titleKey: 'category.creativeCache.title',
        subtitleKey: 'category.creativeCache.subtitle',
        defaultSelected: true,
        safety: 'safe',
        roots: [
          path.join(this.appData, 'Adobe', 'Common', 'Media Cache Files'),
          path.join(this.appData, 'Figma', 'Cache')
        ],
        blockedProcesses: []
      },
      {
        id: 'trash',
        titleKey: 'category.trash.title',
        subtitleKey: 'category.trash.subtitle',
        defaultSelected: false,
        safety: 'review',
        roots: [
          'C:\\$Recycle.Bin'
        ],
        blockedProcesses: []
      },
      {
        id: 'installers',
        titleKey: 'category.installers.title',
        subtitleKey: 'category.installers.subtitle',
        defaultSelected: false,
        safety: 'review',
        roots: [
          path.join(this.userHome, 'Downloads')
        ],
        isInstallerFilter: true,
        blockedProcesses: []
      },
      {
        id: 'systemUpdates',
        titleKey: 'category.systemUpdates.title',
        subtitleKey: 'category.systemUpdates.subtitle',
        defaultSelected: false,
        safety: 'admin',
        roots: [
          path.join(this.winDir, 'SoftwareDistribution', 'Download')
        ],
        blockedProcesses: []
      }
    ];

    return categories;
  }

  isProcessRunning(processNames) {
    if (!processNames || processNames.length === 0) return false;
    if (process.platform !== 'win32') return false;
    try {
      const output = execSync('tasklist /NH /FO CSV', { encoding: 'utf8', stdio: ['pipe', 'pipe', 'ignore'] });
      for (const name of processNames) {
        if (output.toLowerCase().includes(name.toLowerCase())) {
          return true;
        }
      }
    } catch {
      // Fallback
    }
    return false;
  }

  scanCategory(category, excludedPaths = new Set()) {
    let totalBytes = 0;
    let itemCount = 0;

    const blocked = this.isProcessRunning(category.blockedProcesses);
    if (blocked) {
      return {
        category,
        bytes: 0,
        itemCount: 0,
        canClean: false,
        blockedReason: 'runningApp'
      };
    }

    for (const root of category.roots) {
      if (excludedPaths.has(root)) continue;
      if (!fs.existsSync(root)) continue;

      try {
        const stats = fs.statSync(root);
        if (stats.isDirectory()) {
          const files = fs.readdirSync(root);
          for (const file of files) {
            const fullPath = path.join(root, file);
            if (excludedPaths.has(fullPath)) continue;

            if (category.isInstallerFilter) {
              const ext = path.extname(file).toLowerCase();
              if (ext !== '.exe' && ext !== '.msi' && ext !== '.iso') continue;
            }

            try {
              const fileStat = fs.statSync(fullPath);
              if (fileStat.isDirectory()) {
                const dirSize = this.calculateDirectorySize(fullPath, excludedPaths);
                totalBytes += dirSize.bytes;
                itemCount += dirSize.count;
              } else {
                totalBytes += fileStat.size;
                itemCount += 1;
              }
            } catch {
              // Ignore locked/inaccessible files
            }
          }
        }
      } catch {
        // Skip inaccessible roots
      }
    }

    return {
      category,
      bytes: totalBytes,
      itemCount,
      canClean: totalBytes > 0,
      blockedReason: null
    };
  }

  calculateDirectorySize(dirPath, excludedPaths, depth = 0) {
    if (depth > 6) return { bytes: 0, count: 0 };
    let bytes = 0;
    let count = 0;

    try {
      const entries = fs.readdirSync(dirPath);
      for (const entry of entries) {
        const full = path.join(dirPath, entry);
        if (excludedPaths.has(full)) continue;
        try {
          const stat = fs.statSync(full);
          if (stat.isDirectory()) {
            const sub = this.calculateDirectorySize(full, excludedPaths, depth + 1);
            bytes += sub.bytes;
            count += sub.count;
          } else {
            bytes += stat.size;
            count += 1;
          }
        } catch {
          // ignore
        }
      }
    } catch {
      // ignore
    }

    return { bytes, count };
  }

  scanAll(excludedPaths = new Set()) {
    const categories = this.getCategories();
    return categories.map(cat => this.scanCategory(cat, excludedPaths));
  }

  getPreviewItems(category, excludedPaths = new Set()) {
    const items = [];
    for (const root of category.roots) {
      if (excludedPaths.has(root) || !fs.existsSync(root)) continue;
      try {
        const files = fs.readdirSync(root);
        for (const file of files) {
          const fullPath = path.join(root, file);
          if (excludedPaths.has(fullPath)) continue;

          if (category.isInstallerFilter) {
            const ext = path.extname(file).toLowerCase();
            if (ext !== '.exe' && ext !== '.msi' && ext !== '.iso') continue;
          }

          try {
            const stat = fs.statSync(fullPath);
            let size = stat.size;
            if (stat.isDirectory()) {
              size = this.calculateDirectorySize(fullPath, excludedPaths).bytes;
            }
            items.push({
              id: fullPath,
              name: file,
              path: fullPath,
              bytes: size,
              modifiedDate: stat.mtime.toISOString(),
              isDirectory: stat.isDirectory()
            });
            if (items.length >= 80) break;
          } catch {
            // ignore
          }
        }
      } catch {
        // ignore
      }
    }
    return items.sort((a, b) => b.bytes - a.bytes);
  }

  scanLargeFiles(minSizeBytes = 104857600, limit = 50) {
    const userDirs = [
      path.join(this.userHome, 'Downloads'),
      path.join(this.userHome, 'Desktop'),
      path.join(this.userHome, 'Documents'),
      path.join(this.userHome, 'Videos')
    ];

    const results = [];
    for (const dir of userDirs) {
      if (!fs.existsSync(dir)) continue;
      try {
        const files = fs.readdirSync(dir);
        for (const file of files) {
          if (file.startsWith('.')) continue;
          const fullPath = path.join(dir, file);
          try {
            const stat = fs.statSync(fullPath);
            if (!stat.isDirectory() && stat.size >= minSizeBytes) {
              results.push({
                id: fullPath,
                name: file,
                path: fullPath,
                bytes: stat.size,
                modifiedDate: stat.mtime.toISOString(),
                parentFolder: path.basename(dir)
              });
            }
          } catch {
            // ignore
          }
        }
      } catch {
        // ignore
      }
    }

    return results.sort((a, b) => b.bytes - a.bytes).slice(0, limit);
  }

  clean(selectedCategories, excludedPaths = new Set(), preference = 'moveToTrash') {
    let bytesFreed = 0;
    let bytesMovedToTrash = 0;
    let removedCount = 0;
    let skippedCount = 0;

    for (const category of selectedCategories) {
      if (this.isProcessRunning(category.blockedProcesses)) {
        skippedCount++;
        continue;
      }

      for (const root of category.roots) {
        if (excludedPaths.has(root) || !fs.existsSync(root)) continue;

        try {
          const entries = fs.readdirSync(root);
          for (const entry of entries) {
            const fullPath = path.join(root, entry);
            if (excludedPaths.has(fullPath)) {
              skippedCount++;
              continue;
            }

            if (category.isInstallerFilter) {
              const ext = path.extname(entry).toLowerCase();
              if (ext !== '.exe' && ext !== '.msi' && ext !== '.iso') continue;
            }

            try {
              const isDir = stat.isDirectory();
              const itemSize = isDir
                ? this.calculateDirectorySize(fullPath, excludedPaths).bytes
                : stat.size;

              if (preference === 'moveToTrash' && process.platform === 'win32') {
                try {
                  // In Windows, PowerShell can safely send to Recycle Bin
                  const escapedPath = fullPath.replace(/'/g, "''");
                  const vbMethod = isDir ? 'DeleteDirectory' : 'DeleteFile';
                  const psCmd = `powershell.exe -NoProfile -Command "Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.FileIO.FileSystem]::${vbMethod}('${escapedPath}', 'OnlyErrorDialogs', 'SendToRecycleBin')"`;
                  execSync(psCmd, { stdio: 'ignore' });
                  bytesMovedToTrash += itemSize;
                  removedCount++;
                } catch {
                  // Fallback to permanent delete if recycle bin call fails
                  fs.rmSync(fullPath, { recursive: true, force: true });
                  bytesFreed += itemSize;
                  removedCount++;
                }
              } else {
                fs.rmSync(fullPath, { recursive: true, force: true });
                bytesFreed += itemSize;
                removedCount++;
              }
            } catch (err) {
              skippedCount++;
            }
          }
        } catch {
          skippedCount++;
        }
      }
    }

    return {
      bytesFreed,
      bytesMovedToTrash,
      removedCount,
      skippedCount
    };
  }

  getDiskSpaceInfo() {
    try {
      if (typeof fs.statfsSync === 'function') {
        const rootPath = process.platform === 'win32' ? (process.env.SystemDrive || 'C:') + '\\' : '/';
        const stats = fs.statfsSync(rootPath);
        if (stats && stats.blocks && stats.bsize) {
          const total = stats.blocks * stats.bsize;
          const free = (stats.bavail !== undefined ? stats.bavail : stats.bfree) * stats.bsize;
          const used = Math.max(0, total - free);
          const percentUsed = Math.min(100, Math.max(0, Math.round((used / total) * 100)));
          return { total, free, used, percentUsed };
        }
      }
    } catch {
      // Continue to fallback
    }

    try {
      if (process.platform === 'win32') {
        const output = execSync('wmic logicaldisk where DeviceID="C:" get FreeSpace,Size', { encoding: 'utf8' });
        const lines = output.trim().split('\n').map(l => l.trim()).filter(Boolean);
        if (lines.length > 1) {
          const parts = lines[1].split(/\s+/);
          if (parts.length >= 2) {
            const free = parseInt(parts[0], 10);
            const total = parseInt(parts[1], 10);
            if (!isNaN(free) && !isNaN(total) && total > 0) {
              const used = Math.max(0, total - free);
              const percentUsed = Math.min(100, Math.max(0, Math.round((used / total) * 100)));
              return { total, free, used, percentUsed };
            }
          }
        }
      }
    } catch {
      // Continue to fallback
    }

    const total = 256 * 1024 * 1024 * 1024;
    const free = 64 * 1024 * 1024 * 1024;
    return {
      total,
      free,
      used: total - free,
      percentUsed: 75
    };
  }

  getAvailableDiskSpace() {
    return this.getDiskSpaceInfo().free;
  }

  getRAMUsage() {
    const total = os.totalmem();
    const free = os.freemem();
    const used = total - free;
    return {
      total,
      free,
      used,
      percentUsed: Math.round((used / total) * 100)
    };
  }
}

module.exports = CleanerEngineWin;
