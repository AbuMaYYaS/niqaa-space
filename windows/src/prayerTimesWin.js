// Offline Prayer Times Engine for Niqaa Windows

const CITIES = [
  { id: 'makkah', nameAr: 'مكة المكرمة', nameEn: 'Makkah', latitude: 21.4225, longitude: 39.8262, timeZoneOffset: 3.0 },
  { id: 'madinah', nameAr: 'المدينة المنورة', nameEn: 'Madinah', latitude: 24.4672, longitude: 39.6111, timeZoneOffset: 3.0 },
  { id: 'riyadh', nameAr: 'الرياض', nameEn: 'Riyadh', latitude: 24.7136, longitude: 46.6753, timeZoneOffset: 3.0 },
  { id: 'jeddah', nameAr: 'جدة', nameEn: 'Jeddah', latitude: 21.5433, longitude: 39.1728, timeZoneOffset: 3.0 },
  { id: 'dammam', nameAr: 'الدمام', nameEn: 'Dammam', latitude: 26.4207, longitude: 50.0888, timeZoneOffset: 3.0 },
  { id: 'cairo', nameAr: 'القاهرة', nameEn: 'Cairo', latitude: 30.0444, longitude: 31.2357, timeZoneOffset: 2.0 },
  { id: 'dubai', nameAr: 'دبي', nameEn: 'Dubai', latitude: 25.2048, longitude: 55.2708, timeZoneOffset: 4.0 },
  { id: 'kuwait', nameAr: 'الكويت', nameEn: 'Kuwait City', latitude: 29.3759, longitude: 47.9774, timeZoneOffset: 3.0 },
  { id: 'doha', nameAr: 'الدوحة', nameEn: 'Doha', latitude: 25.2854, longitude: 51.5310, timeZoneOffset: 3.0 },
  { id: 'muscat', nameAr: 'مسقط', nameEn: 'Muscat', latitude: 23.5880, longitude: 58.3829, timeZoneOffset: 4.0 },
  { id: 'manama', nameAr: 'المنامة', nameEn: 'Manama', latitude: 26.2285, longitude: 50.5860, timeZoneOffset: 3.0 },
  { id: 'amman', nameAr: 'عمّان', nameEn: 'Amman', latitude: 31.9454, longitude: 35.9284, timeZoneOffset: 3.0 },
  { id: 'istanbul', nameAr: 'إسطنبول', nameEn: 'Istanbul', latitude: 41.0082, longitude: 28.9784, timeZoneOffset: 3.0 },
  { id: 'london', nameAr: 'لندن', nameEn: 'London', latitude: 51.5074, longitude: -0.1278, timeZoneOffset: 0.0 },
  { id: 'newyork', nameAr: 'نيويورك', nameEn: 'New York', latitude: 40.7128, longitude: -74.0060, timeZoneOffset: -5.0 }
];

function getCity(cityId) {
  return CITIES.find(c => c.id === cityId) || CITIES[2]; // default Riyadh
}

function calculatePrayerTimes(city, date = new Date()) {
  const startOfYear = new Date(date.getFullYear(), 0, 1);
  const dayOfYear = Math.floor((date - startOfYear) / (24 * 60 * 60 * 1000)) + 1;

  const b = 2.0 * Math.PI * (dayOfYear - 81.0) / 365.0;
  const eot = 9.87 * Math.sin(2 * b) - 7.53 * Math.cos(b) - 1.5 * Math.sin(b);
  const declination = 23.45 * Math.sin(2.0 * Math.PI * (284.0 + dayOfYear) / 365.0) * (Math.PI / 180.0);
  const latRad = city.latitude * (Math.PI / 180.0);

  const solarNoonHours = 12.0 + (4.0 * (city.longitude - (city.timeZoneOffset * 15.0)) - eot) / 60.0;

  function hourAngle(altitudeDeg) {
    const altRad = altitudeDeg * (Math.PI / 180.0);
    const cosHA = (Math.sin(altRad) - Math.sin(latRad) * Math.sin(declination)) / (Math.cos(latRad) * Math.cos(declination));
    if (cosHA < -1.0) return 12.0;
    if (cosHA > 1.0) return 0.0;
    return Math.acos(cosHA) * (180.0 / Math.PI) / 15.0;
  }

  const fajrHA = hourAngle(-18.5);
  const sunriseHA = hourAngle(-0.833);

  const asrAltRad = Math.atan(1.0 / (1.0 + Math.tan(Math.abs(latRad - declination))));
  const asrHA = hourAngle(asrAltRad * (180.0 / Math.PI));

  const fajrH = solarNoonHours - fajrHA;
  const sunriseH = solarNoonHours - sunriseHA;
  const dhuhrH = solarNoonHours;
  const asrH = solarNoonHours + asrHA;
  const maghribH = solarNoonHours + sunriseHA;
  const ishaH = maghribH + 1.5;

  function formatTime(hDouble) {
    let norm = hDouble % 24.0;
    if (norm < 0) norm += 24.0;
    const hours = Math.floor(norm);
    const mins = Math.floor((norm - hours) * 60.0);
    return `${String(hours).padStart(2, '0')}:${String(mins).padStart(2, '0')}`;
  }

  function makeDate(hDouble) {
    let norm = hDouble % 24.0;
    if (norm < 0) norm += 24.0;
    const hours = Math.floor(norm);
    const mins = Math.floor((norm - hours) * 60.0);
    const d = new Date(date);
    d.setHours(hours, mins, 0, 0);
    return d;
  }

  return {
    times: {
      fajr: formatTime(fajrH),
      sunrise: formatTime(sunriseH),
      dhuhr: formatTime(dhuhrH),
      asr: formatTime(asrH),
      maghrib: formatTime(maghribH),
      isha: formatTime(ishaH)
    },
    dates: {
      fajr: makeDate(fajrH),
      sunrise: makeDate(sunriseH),
      dhuhr: makeDate(dhuhrH),
      asr: makeDate(asrH),
      maghrib: makeDate(maghribH),
      isha: makeDate(ishaH)
    }
  };
}

function getNextPrayer(cityId, now = new Date()) {
  const city = getCity(cityId);
  const day = calculatePrayerTimes(city, now);
  const order = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

  for (const p of order) {
    const pDate = day.dates[p];
    if (pDate > now) {
      const diffMs = pDate - now;
      const hours = Math.floor(diffMs / (1000 * 60 * 60));
      const mins = Math.floor((diffMs % (1000 * 60 * 60)) / (1000 * 60));
      return {
        prayer: p,
        time: day.times[p],
        remainingFormatted: `${String(hours).padStart(2, '0')}:${String(mins).padStart(2, '0')}`,
        allTimes: day.times
      };
    }
  }

  // Next day Fajr
  const tomorrow = new Date(now);
  tomorrow.setDate(tomorrow.getDate() + 1);
  const tomorrowDay = calculatePrayerTimes(city, tomorrow);
  const diffMs = tomorrowDay.dates.fajr - now;
  const hours = Math.floor(diffMs / (1000 * 60 * 60));
  const mins = Math.floor((diffMs % (1000 * 60 * 60)) / (1000 * 60));

  return {
    prayer: 'fajr',
    time: tomorrowDay.times.fajr,
    remainingFormatted: `${String(hours).padStart(2, '0')}:${String(mins).padStart(2, '0')}`,
    allTimes: day.times
  };
}

module.exports = {
  CITIES,
  getCity,
  calculatePrayerTimes,
  getNextPrayer
};
