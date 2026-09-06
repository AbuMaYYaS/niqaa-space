// Niqaa Windows UI Controller

let locales = {};
let dhikrList = [];
let currentDhikrIndex = 0;
let currentDhikrTimer = null;
let currentPrefs = {};
let scanResults = [];
let selectedCategoryIDs = new Set();
let activeTab = 'clean';

// Helper: Format Bytes
function formatBytes(bytes) {
  if (!bytes || bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(1)) + ' ' + sizes[i];
}

// Helper: Translate Key
function t(key) {
  const lang = currentPrefs.language || 'ar';
  if (locales[lang] && locales[lang][key]) {
    return locales[lang][key];
  }
  if (locales['ar'] && locales['ar'][key]) {
    return locales['ar'][key];
  }
  if (locales['en'] && locales['en'][key]) {
    return locales['en'][key];
  }
  return key;
}

// Apply Localization to DOM
function applyTranslations() {
  const lang = currentPrefs.language || 'ar';
  document.documentElement.lang = lang;
  document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
  document.body.setAttribute('dir', lang === 'ar' ? 'rtl' : 'ltr');

  document.querySelectorAll('[data-i18n]').forEach(el => {
    const key = el.getAttribute('data-i18n');
    el.textContent = t(key);
  });

  const langSelect = document.getElementById('lang-selector');
  if (langSelect) langSelect.value = lang;
}

// Dhikr Engine
function getFilteredDhikrList() {
  if (!currentPrefs.dhikrSchedule || currentPrefs.dhikrSchedule === 'all') {
    return dhikrList;
  }

  const hour = new Date().getHours();
  let preferredCat = 'general';
  if (hour >= 4 && hour < 12) {
    preferredCat = 'morning';
  } else if (hour >= 15 && hour < 20) {
    preferredCat = 'evening';
  } else if (hour >= 20 || hour < 4) {
    preferredCat = 'night';
  }

  const filtered = dhikrList.filter(d => d.category === preferredCat || d.category === 'general');
  return filtered.length > 0 ? filtered : dhikrList;
}

function updateDhikrDisplay() {
  const list = getFilteredDhikrList();
  if (list.length === 0) return;

  if (currentDhikrIndex >= list.length) currentDhikrIndex = 0;
  if (currentDhikrIndex < 0) currentDhikrIndex = list.length - 1;

  const item = list[currentDhikrIndex];
  const arEl = document.getElementById('dhikr-text-ar');
  const enEl = document.getElementById('dhikr-text-en');

  if (arEl) arEl.textContent = item.arabic;
  if (enEl) enEl.textContent = item.english;

  const mode = currentPrefs.dhikrMode || 'both';
  if (arEl) arEl.style.display = mode === 'english' ? 'none' : 'inline';
  if (enEl) enEl.style.display = mode === 'arabic' ? 'none' : 'inline';
}

function startDhikrTimer() {
  if (currentDhikrTimer) clearInterval(currentDhikrTimer);
  const intervalSec = (currentPrefs.dhikrInterval || 5);
  currentDhikrTimer = setInterval(() => {
    currentDhikrIndex++;
    updateDhikrDisplay();
  }, intervalSec * 1000);
}

function copyCurrentDhikr() {
  const list = getFilteredDhikrList();
  if (list.length === 0) return;
  const item = list[currentDhikrIndex];
  const textToCopy = `${item.arabic} - ${item.english}`;

  if (window.api && window.api.copyToClipboard) {
    window.api.copyToClipboard(textToCopy);
  } else {
    navigator.clipboard.writeText(textToCopy);
  }

  const toast = document.getElementById('dhikr-toast');
  if (toast) {
    toast.classList.add('show');
    setTimeout(() => toast.classList.remove('show'), 1500);
  }
}

// Category Icons Mapping
function getCategoryIcon(id) {
  const icons = {
    userCaches: '📂',
    temporary: '⚡',
    logs: '📝',
    appStore: '🛍️',
    chromeCache: '🌐',
    edgeCache: '🧭',
    otherBrowsers: '🦊',
    crashReports: '⚠️',
    prefetch: '🚀',
    developerCaches: '💻',
    dockerCache: '🐳',
    creativeCache: '🎨',
    trash: '🗑️',
    installers: '📦',
    systemUpdates: '🔄'
  };
  return icons[id] || '📁';
}

// Render Categories in Clean Tab
function renderCategories() {
  const listContainer = document.getElementById('categories-list');
  if (!listContainer) return;
  listContainer.innerHTML = '';

  let totalReclaimable = 0;
  let totalSelected = 0;

  scanResults.forEach(item => {
    totalReclaimable += (item.bytes || 0);
    const isChecked = selectedCategoryIDs.has(item.category.id);
    if (isChecked && item.canClean) {
      totalSelected += (item.bytes || 0);
    }

    const card = document.createElement('div');
    card.className = `category-card ${!item.canClean ? 'disabled' : ''}`;

    const safetyBadgeClass = item.category.safety || 'safe';
    const safetyText = t(safetyBadgeClass);

    card.innerHTML = `
      <div class="card-leading">
        <input type="checkbox" class="custom-checkbox" data-id="${item.category.id}" ${isChecked ? 'checked' : ''} ${!item.canClean ? 'disabled' : ''}>
        <span class="category-icon">${getCategoryIcon(item.category.id)}</span>
        <div class="category-meta">
          <span class="category-title">${t(item.category.titleKey)}</span>
          <span class="category-subtitle">${t(item.category.subtitleKey)}</span>
        </div>
      </div>
      <div class="card-trailing">
        <div style="text-align: end;">
          <div class="badge-size">${formatBytes(item.bytes)}</div>
          <div class="badge-count">${item.itemCount || 0} ${t('items')}</div>
        </div>
        <span class="badge-safety ${safetyBadgeClass}">${safetyText}</span>
      </div>
    `;

    // Toggle Selection
    const checkbox = card.querySelector('.custom-checkbox');
    checkbox.addEventListener('click', (e) => e.stopPropagation());
    checkbox.addEventListener('change', (e) => {
      if (e.target.checked) {
        selectedCategoryIDs.add(item.category.id);
      } else {
        selectedCategoryIDs.remove ? selectedCategoryIDs.remove(item.category.id) : selectedCategoryIDs.delete(item.category.id);
      }
      updateStats();
    });

    card.addEventListener('click', () => {
      if (!item.canClean) return;
      const nextChecked = !selectedCategoryIDs.has(item.category.id);
      if (nextChecked) {
        selectedCategoryIDs.add(item.category.id);
      } else {
        selectedCategoryIDs.delete(item.category.id);
      }
      checkbox.checked = nextChecked;
      updateStats();
    });

    listContainer.appendChild(card);
  });

  // Update stats summary strip
  document.getElementById('stat-reclaimable').textContent = formatBytes(totalReclaimable);
  document.getElementById('stat-selected').textContent = formatBytes(totalSelected);
  document.getElementById('clean-bytes-badge').textContent = formatBytes(totalSelected);
}

function updateStats() {
  let totalSelected = 0;
  scanResults.forEach(item => {
    if (selectedCategoryIDs.has(item.category.id) && item.canClean) {
      totalSelected += (item.bytes || 0);
    }
  });
  document.getElementById('stat-selected').textContent = formatBytes(totalSelected);
  document.getElementById('clean-bytes-badge').textContent = formatBytes(totalSelected);
}

// Perform Scan
async function performScan() {
  const indicator = document.getElementById('scan-progress-indicator');
  const statusText = document.getElementById('status-text');
  indicator.classList.remove('hidden');
  statusText.textContent = t('scanning');

  try {
    if (window.api) {
      scanResults = await window.api.scan(currentPrefs.exclusions || []);
      const diskSpace = await window.api.getDiskSpace();
      document.getElementById('stat-disk-space').textContent = formatBytes(diskSpace);
    }
    statusText.textContent = t('scanComplete');
  } catch (err) {
    statusText.textContent = 'خطأ في الفحص';
  } finally {
    indicator.classList.add('hidden');
    renderCategories();
  }
}

// Perform Clean
async function performClean() {
  const statusText = document.getElementById('status-text');
  statusText.textContent = t('cleaning');

  const selectedCategories = scanResults
    .filter(r => selectedCategoryIDs.has(r.category.id) && r.canClean)
    .map(r => r.category);

  if (selectedCategories.length === 0) {
    statusText.textContent = t('nothingSelected');
    return;
  }

  try {
    if (window.api) {
      const summary = await window.api.clean(
        selectedCategories,
        currentPrefs.exclusions || [],
        currentPrefs.cleanupPreference || 'moveToTrash'
      );

      // Record in history
      const historyEntry = {
        date: new Date().toLocaleString(),
        freed: summary.bytesFreed + summary.bytesMovedToTrash,
        removed: summary.removedCount,
        skipped: summary.skippedCount
      };
      currentPrefs.history = currentPrefs.history || [];
      currentPrefs.history.unshift(historyEntry);
      if (currentPrefs.history.length > 20) currentPrefs.history.pop();
      await window.api.savePreferences(currentPrefs);

      statusText.textContent = summary.skippedCount > 0 ? t('partialClean') : t('cleanComplete');
      await performScan();
      await refreshDisk();
      renderHistory();
    }
  } catch (err) {
    statusText.textContent = 'خطأ أثناء التنظيف';
  }
}

// Disk Space Live Monitor
async function refreshDisk() {
  if (!window.api) return;
  const disk = await window.api.getDiskInfo();
  if (!disk) return;

  const usageEl = document.getElementById('disk-usage-text');
  const detailsEl = document.getElementById('disk-details-text');
  const progressEl = document.getElementById('disk-progress');
  const statSpaceEl = document.getElementById('stat-disk-space');

  if (usageEl) usageEl.textContent = `${disk.percentUsed}%`;
  if (detailsEl) detailsEl.textContent = `${formatBytes(disk.free)} / ${formatBytes(disk.total)}`;
  if (statSpaceEl) statSpaceEl.textContent = formatBytes(disk.free);

  if (progressEl) {
    progressEl.style.width = `${disk.percentUsed}%`;
    if (disk.percentUsed >= 95) {
      progressEl.style.background = 'var(--accent-red, #ff453a)';
    } else if (disk.percentUsed >= 85) {
      progressEl.style.background = 'var(--accent-orange, #ff9f0a)';
    } else {
      progressEl.style.background = '#30b0c7';
    }
  }
}

// RAM Live Monitor
async function refreshRAM() {
  if (!window.api) return;
  const ram = await window.api.getRAM();
  const usageEl = document.getElementById('ram-usage-text');
  const detailsEl = document.getElementById('ram-details-text');
  const progressEl = document.getElementById('ram-progress');
  if (usageEl) usageEl.textContent = `${ram.percentUsed}%`;
  if (detailsEl) detailsEl.textContent = `${formatBytes(ram.used)} / ${formatBytes(ram.total)}`;
  if (progressEl) {
    progressEl.style.width = `${ram.percentUsed}%`;
    if (ram.percentUsed > 85) {
      progressEl.style.background = 'var(--accent-orange, #ff9f0a)';
    } else {
      progressEl.style.background = 'var(--accent-blue, #0a84ff)';
    }
  }
}

// Large Files Inspector
async function loadLargeFiles() {
  const list = document.getElementById('large-files-list');
  if (!list) return;
  list.innerHTML = '<div class="empty-state">جاري فحص المجلدات...</div>';

  if (window.api) {
    const files = await window.api.getLargeFiles();
    list.innerHTML = '';
    if (files.length === 0) {
      list.innerHTML = `<div class="empty-state">${t('noLargeFiles')}</div>`;
      return;
    }

    files.forEach(file => {
      const row = document.createElement('div');
      row.className = 'large-file-row';
      row.innerHTML = `
        <div class="file-meta-col">
          <span class="file-name" title="${file.path}">📁 ${file.name}</span>
          <span class="file-path">${file.path}</span>
        </div>
        <div style="display: flex; align-items: center; gap: 8px;">
          <span class="badge-size" style="color: var(--accent-orange);">${formatBytes(file.bytes)}</span>
          <button class="btn-reveal" title="${t('showInFinder')}">🔍 عرض</button>
        </div>
      `;

      row.querySelector('.btn-reveal').addEventListener('click', () => {
        window.api.revealInFolder(file.path);
      });

      list.appendChild(row);
    });
  }
}

// History Renderer
function renderHistory() {
  const list = document.getElementById('history-list');
  if (!list) return;
  const history = currentPrefs.history || [];
  if (history.length === 0) {
    list.innerHTML = `<div class="empty-state">${t('noHistory')}</div>`;
    return;
  }

  list.innerHTML = '';
  history.forEach(item => {
    const card = document.createElement('div');
    card.className = 'category-card';
    card.innerHTML = `
      <div class="card-leading">
        <span class="category-icon">✨</span>
        <div class="category-meta">
          <span class="category-title">${t('freed')}: ${formatBytes(item.freed)}</span>
          <span class="category-subtitle">${item.date} • ${item.removed} ${t('items')}</span>
        </div>
      </div>
    `;
    list.appendChild(card);
  });
}

// Tab Switching
function activateTab(tabId) {
  document.querySelectorAll('.tab-btn').forEach(b => {
    if (b.getAttribute('data-tab') === tabId) {
      b.classList.add('active');
    } else {
      b.classList.remove('active');
    }
  });
  document.querySelectorAll('.tab-view').forEach(v => v.classList.remove('active'));

  activeTab = tabId;
  const targetView = document.getElementById(`tab-${tabId}`) || document.getElementById(`tab-${tabId.replace(/([A-Z])/g, '-$1').toLowerCase()}`);
  if (targetView) targetView.classList.add('active');

  if (tabId === 'largeFiles') loadLargeFiles();
  if (tabId === 'history') renderHistory();
}

// Setup Event Listeners
function setupEvents() {
  // Lang selector
  document.getElementById('lang-selector').addEventListener('change', async (e) => {
    currentPrefs.language = e.target.value;
    applyTranslations();
    updateDhikrDisplay();
    renderCategories();
    renderHistory();
    if (window.api) await window.api.savePreferences(currentPrefs);
  });

  // Tab buttons
  document.querySelectorAll('.tab-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      activateTab(btn.getAttribute('data-tab'));
    });
  });

  // Dhikr controls
  document.getElementById('dhikr-clickable').addEventListener('click', copyCurrentDhikr);
  document.getElementById('dhikr-prev').addEventListener('click', (e) => {
    e.stopPropagation();
    currentDhikrIndex--;
    updateDhikrDisplay();
  });
  document.getElementById('dhikr-next').addEventListener('click', (e) => {
    e.stopPropagation();
    currentDhikrIndex++;
    updateDhikrDisplay();
  });

  // Scan & Clean buttons
  document.getElementById('btn-scan').addEventListener('click', performScan);
  document.getElementById('btn-clean').addEventListener('click', () => {
    document.getElementById('confirm-modal').classList.remove('hidden');
  });
  document.getElementById('btn-cancel-clean').addEventListener('click', () => {
    document.getElementById('confirm-modal').classList.add('hidden');
  });
  document.getElementById('btn-execute-clean').addEventListener('click', () => {
    document.getElementById('confirm-modal').classList.add('hidden');
    performClean();
  });

  // Select all / Deselect all
  document.getElementById('btn-select-all').addEventListener('click', () => {
    scanResults.filter(r => r.canClean).forEach(r => selectedCategoryIDs.add(r.category.id));
    renderCategories();
  });
  document.getElementById('btn-deselect-all').addEventListener('click', () => {
    selectedCategoryIDs.clear();
    renderCategories();
  });

  // Disk Space Refresh
  const refreshDiskBtn = document.getElementById('btn-refresh-disk');
  if (refreshDiskBtn) {
    refreshDiskBtn.addEventListener('click', refreshDisk);
  }

  // RAM Refresh
  const refreshRamBtn = document.getElementById('btn-refresh-ram');
  if (refreshRamBtn) {
    refreshRamBtn.addEventListener('click', refreshRAM);
  }

  // Large files refresh
  document.getElementById('btn-scan-large-files').addEventListener('click', loadLargeFiles);

  // Close window
  document.getElementById('btn-close-window').addEventListener('click', () => {
    if (window.api) window.api.closeWindow();
  });

  // Quit
  document.getElementById('btn-quit-app').addEventListener('click', () => {
    if (window.api) window.api.quitApp();
  });

  // Settings Toggles
  const bindCheckbox = (id, key) => {
    const el = document.getElementById(id);
    if (!el) return;
    el.checked = !!currentPrefs[key];
    el.addEventListener('change', async () => {
      currentPrefs[key] = el.checked;
      if (window.api) await window.api.savePreferences(currentPrefs);
      if (key === 'dhikrEnabled') {
        document.getElementById('dhikr-ticker').style.display = el.checked ? 'flex' : 'none';
      }
    });
  };

  bindCheckbox('setting-tray-space', 'showMenuBarSpace');
  bindCheckbox('setting-hotkey', 'globalHotkeyEnabled');
  bindCheckbox('setting-auto-scan', 'autoScanAtLaunch');
  bindCheckbox('setting-low-disk-alert', 'lowDiskAlert');
  bindCheckbox('setting-dhikr-enabled', 'dhikrEnabled');
  bindCheckbox('setting-dhikr-reminder', 'dhikrReminderEnabled');
  bindCheckbox('setting-dhikr-sound', 'dhikrSoundEnabled');
  bindCheckbox('setting-prayer-enabled', 'prayerTimesEnabled');
  bindCheckbox('setting-prayer-reminder', 'prayerReminderEnabled');

  const prayerEnabledCheckbox = document.getElementById('setting-prayer-enabled');
  if (prayerEnabledCheckbox) {
    const cityGroup = document.getElementById('prayer-city-group');
    if (cityGroup) cityGroup.classList.toggle('hidden', !currentPrefs.prayerTimesEnabled);
    prayerEnabledCheckbox.addEventListener('change', () => {
      if (cityGroup) cityGroup.classList.toggle('hidden', !prayerEnabledCheckbox.checked);
      refreshPrayerTimes();
    });
  }

  const citySelect = document.getElementById('setting-prayer-city');
  if (citySelect) {
    citySelect.value = currentPrefs.prayerCity || 'riyadh';
    citySelect.addEventListener('change', async (e) => {
      currentPrefs.prayerCity = e.target.value;
      if (window.api) await window.api.savePreferences(currentPrefs);
      refreshPrayerTimes();
    });
  }

  const toggleDetailsBtn = document.getElementById('btn-toggle-prayer-details');
  if (toggleDetailsBtn) {
    toggleDetailsBtn.addEventListener('click', () => {
      showPrayerDetails = !showPrayerDetails;
      const details = document.getElementById('prayer-details-card');
      if (details) details.classList.toggle('hidden', !showPrayerDetails);
      toggleDetailsBtn.textContent = showPrayerDetails ? '▴' : '▾';
    });
  }

  document.getElementById('setting-cleanup-mode').addEventListener('change', async (e) => {
    currentPrefs.cleanupPreference = e.target.value;
    if (window.api) await window.api.savePreferences(currentPrefs);
  });

  document.getElementById('setting-dhikr-schedule').addEventListener('change', async (e) => {
    currentPrefs.dhikrSchedule = e.target.value;
    updateDhikrDisplay();
    if (window.api) await window.api.savePreferences(currentPrefs);
  });
}

let showPrayerDetails = false;

async function refreshPrayerTimes() {
  const strip = document.getElementById('prayer-strip');
  const details = document.getElementById('prayer-details-card');
  if (!currentPrefs.prayerTimesEnabled) {
    if (strip) strip.classList.add('hidden');
    if (details) details.classList.add('hidden');
    return;
  }

  if (window.api && window.api.getPrayerTimes) {
    const next = await window.api.getPrayerTimes(currentPrefs.prayerCity || 'riyadh');
    if (next) {
      if (strip) strip.classList.remove('hidden');
      const nameEl = document.getElementById('prayer-next-name');
      const timeEl = document.getElementById('prayer-next-time');
      if (nameEl) nameEl.textContent = t(`prayer.${next.prayer}`);
      if (timeEl) timeEl.textContent = next.remainingFormatted;

      if (next.allTimes) {
        document.getElementById('ptime-fajr').textContent = next.allTimes.fajr;
        document.getElementById('ptime-sunrise').textContent = next.allTimes.sunrise;
        document.getElementById('ptime-dhuhr').textContent = next.allTimes.dhuhr;
        document.getElementById('ptime-asr').textContent = next.allTimes.asr;
        document.getElementById('ptime-maghrib').textContent = next.allTimes.maghrib;
        document.getElementById('ptime-isha').textContent = next.allTimes.isha;
      }
    }
  }
}

// Initial Boot
async function init() {
  try {
    // Load locales & dhikr data
    const locRes = await fetch('../locales.json');
    locales = await locRes.json();

    const dhikrRes = await fetch('../dhikrData.json');
    dhikrList = await dhikrRes.json();
  } catch (err) {
    console.warn('Fetched offline data fallback:', err);
  }

  if (window.api) {
    currentPrefs = await window.api.getPreferences();
  }

  applyTranslations();
  setupEvents();
  updateDhikrDisplay();
  startDhikrTimer();
  refreshDisk();
  refreshRAM();
  refreshPrayerTimes();
  performScan();

  // Tray menu Quick Scan event
  if (window.api && window.api.onTriggerScan) {
    window.api.onTriggerScan(() => {
      activateTab('clean');
      performScan();
    });
  }

  // Periodic updates
  setInterval(refreshDisk, 10000);
  setInterval(refreshRAM, 5000);
  setInterval(refreshPrayerTimes, 30000);
}

window.addEventListener('DOMContentLoaded', init);
