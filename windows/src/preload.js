const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('api', {
  scan: (exclusions) => ipcRenderer.invoke('cleaner:scan', exclusions),
  clean: (categories, exclusions, preference) => ipcRenderer.invoke('cleaner:clean', categories, exclusions, preference),
  getPreview: (category, exclusions) => ipcRenderer.invoke('cleaner:preview', category, exclusions),
  getLargeFiles: () => ipcRenderer.invoke('cleaner:largeFiles'),
  getDiskSpace: () => ipcRenderer.invoke('cleaner:diskSpace'),
  getRAM: () => ipcRenderer.invoke('cleaner:getRAM'),
  optimizeRAM: () => ipcRenderer.invoke('cleaner:optimizeRAM'),
  revealInFolder: (filePath) => ipcRenderer.invoke('shell:reveal', filePath),
  openRecycleBin: () => ipcRenderer.invoke('shell:openRecycleBin'),
  copyToClipboard: (text) => ipcRenderer.invoke('clipboard:write', text),
  getPreferences: () => ipcRenderer.invoke('prefs:get'),
  savePreferences: (prefs) => ipcRenderer.invoke('prefs:save', prefs),
  sendNotification: (title, body) => ipcRenderer.invoke('notify:send', title, body),
  closeWindow: () => ipcRenderer.invoke('window:close'),
  getPrayerTimes: (cityId) => ipcRenderer.invoke('prayer:getTimes', cityId),
  quitApp: () => ipcRenderer.invoke('app:quit')
});
