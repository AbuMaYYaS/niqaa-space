import Foundation
import UserNotifications

enum AppPreferences {
    static let language = "NiqaaSpace.Language"
    static let history = "NiqaaSpace.History"
    static let exclusions = "NiqaaSpace.Exclusions"
    static let dhikrEnabled = "NiqaaSpace.Dhikr.Enabled"
    static let dhikrInterval = "NiqaaSpace.Dhikr.Interval"
    static let dhikrMode = "NiqaaSpace.Dhikr.Mode"
    static let dhikrReminderEnabled = "NiqaaSpace.Dhikr.Reminder.Enabled"
    static let dhikrReminderMinutes = "NiqaaSpace.Dhikr.Reminder.Minutes"
    static let autoScan = "NiqaaSpace.AutoScan"
    static let cleanupPreference = "NiqaaSpace.Cleanup.Preference"

    static func notifyChanged() {
        NotificationCenter.default.post(name: .niqaaPreferencesChanged, object: nil)
    }
}

extension Notification.Name {
    static let niqaaPreferencesChanged = Notification.Name("NiqaaSpace.PreferencesChanged")
}

enum DhikrLibrary {
    static let entries: [(arabic: String, english: String)] = [
        ("سبحان الله", "Glory be to Allah"),
        ("الحمد لله", "All praise belongs to Allah"),
        ("الله أكبر", "Allah is the Greatest"),
        ("لا إله إلا الله", "There is no god but Allah"),
        ("أستغفر الله", "I seek Allah's forgiveness"),
        ("سبحان الله وبحمده", "Glory and praise be to Allah"),
        ("سبحان الله العظيم", "Glory be to Allah, the Magnificent"),
        ("لا حول ولا قوة إلا بالله", "There is no power or strength except through Allah"),
        ("اللهم صل وسلم على نبينا محمد", "O Allah, send peace and blessings upon Muhammad"),
        ("أستغفر الله وأتوب إليه", "I seek Allah's forgiveness and turn to Him"),
        ("حسبي الله ونعم الوكيل", "Allah is sufficient for me, and He is the best disposer"),
        ("رضيت بالله ربًا وبالإسلام دينًا وبمحمد ﷺ نبيًا", "I am pleased with Allah as Lord, Islam as religion, and Muhammad as Prophet"),
        ("اللهم إنك عفو تحب العفو فاعف عني", "O Allah, You are Pardoning and love pardon, so pardon me"),
        ("اللهم آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار", "Our Lord, give us good in this world and the next, and protect us from the Fire"),
        ("رب اغفر لي وتب علي إنك أنت التواب الرحيم", "My Lord, forgive me and accept my repentance"),
        ("اللهم أعني على ذكرك وشكرك وحسن عبادتك", "O Allah, help me remember You, thank You, and worship You well"),
        ("اللهم إني أسألك الهدى والتقى والعفاف والغنى", "O Allah, I ask You for guidance, piety, chastity, and sufficiency"),
        ("اللهم يا مقلب القلوب ثبت قلبي على دينك", "O Turner of hearts, keep my heart firm upon Your religion"),
        ("ربنا ظلمنا أنفسنا وإن لم تغفر لنا وترحمنا لنكونن من الخاسرين", "Our Lord, we wronged ourselves; if You do not forgive us and have mercy on us, we will be lost"),
        ("رب اشرح لي صدري ويسر لي أمري", "My Lord, expand my chest and ease my task"),
        ("اللهم إني أعوذ بك من الهم والحزن", "O Allah, I seek refuge in You from worry and grief"),
        ("اللهم إني أعوذ بك من العجز والكسل", "O Allah, I seek refuge in You from incapacity and laziness"),
        ("اللهم إني أعوذ بك من الجبن والبخل", "O Allah, I seek refuge in You from cowardice and miserliness"),
        ("يا حي يا قيوم برحمتك أستغيث", "O Ever-Living, Sustainer, by Your mercy I seek help"),
        ("اللهم أصلح لي شأني كله", "O Allah, set right all my affairs"),
        ("اللهم لا تكلني إلى نفسي طرفة عين", "O Allah, do not leave me to myself for even a blink"),
        ("رب زدني علمًا", "My Lord, increase me in knowledge"),
        ("رب هب لي حكمًا وألحقني بالصالحين", "My Lord, grant me wisdom and join me with the righteous"),
        ("اللهم بارك لي في وقتي وعملي", "O Allah, bless my time and work"),
        ("اللهم اجعل القرآن ربيع قلبي", "O Allah, make the Quran the spring of my heart"),
        ("اللهم نور قلبي وسمعي وبصري", "O Allah, illuminate my heart, hearing, and sight"),
        ("اللهم إني أسألك العفو والعافية", "O Allah, I ask You for pardon and well-being"),
        ("اللهم احفظني من بين يدي ومن خلفي", "O Allah, protect me from before me and behind me"),
        ("اللهم ارزقني رزقًا طيبًا مباركًا", "O Allah, grant me good and blessed provision"),
        ("اللهم اغفر للمؤمنين والمؤمنات", "O Allah, forgive the believing men and women"),
        ("ربنا تقبل منا إنك أنت السميع العليم", "Our Lord, accept from us; You are the Hearing, the Knowing"),
        ("اللهم اجعلني من التوابين واجعلني من المتطهرين", "O Allah, make me among those who repent and purify themselves"),
        ("اللهم إني أسألك الجنة وأعوذ بك من النار", "O Allah, I ask You for Paradise and seek refuge from the Fire"),
        ("اللهم إني أسألك حسن الخاتمة", "O Allah, I ask You for a good ending"),
        ("اللهم إني أسألك قلبًا سليمًا", "O Allah, I ask You for a sound heart"),
        ("اللهم اجعل عملي خالصًا لوجهك", "O Allah, make my work sincere for Your sake"),
        ("اللهم انفعني بما علمتني وعلمني ما ينفعني", "O Allah, benefit me with what You taught me and teach me what benefits me"),
        ("اللهم إني أسألك من فضلك ورحمتك", "O Allah, I ask from Your bounty and mercy"),
        ("ربنا آتنا من لدنك رحمة وهيئ لنا من أمرنا رشدًا", "Our Lord, grant us mercy from Yourself and guide our affair"),
        ("اللهم اكفني بحلالك عن حرامك", "O Allah, suffice me with what is lawful over what is unlawful"),
        ("اللهم طهر قلبي من النفاق", "O Allah, purify my heart from hypocrisy"),
        ("اللهم اجعل لساني عامرًا بذكرك", "O Allah, keep my tongue alive with Your remembrance"),
        ("اللهم اجعلني لك شاكرًا لك ذاكرًا", "O Allah, make me grateful to You and remembering You"),
        ("اللهم سلم قلبي من الحسد والغل", "O Allah, protect my heart from envy and resentment"),
        ("اللهم اجعلني مباركًا أينما كنت", "O Allah, make me blessed wherever I am"),
        ("اللهم اهدني وسددني", "O Allah, guide me and keep me upright"),
        ("اللهم ألهمني رشدي وقني شر نفسي", "O Allah, inspire my right guidance and protect me from myself"),
        ("اللهم اجعل خير عمري آخره", "O Allah, make the best of my life its end"),
        ("اللهم اجعل خير عملي خواتمه", "O Allah, make the best of my deeds their endings"),
        ("سبحانك اللهم وبحمدك، أشهد أن لا إله إلا أنت", "Glory and praise be to You, O Allah; I bear witness there is no god but You")
    ]
}

struct DhikrRotator: Sendable {
    private var queue: [(arabic: String, english: String)] = DhikrLibrary.entries.shuffled()
    private var lastArabic: String?

    mutating func next() -> (arabic: String, english: String) {
        if queue.isEmpty {
            queue = DhikrLibrary.entries.shuffled()
            if let lastArabic, queue.first?.arabic == lastArabic, queue.count > 1 {
                queue.swapAt(0, 1)
            }
        }

        let entry = queue.removeFirst()
        lastArabic = entry.arabic
        return entry
    }
}

final class DhikrReminderController: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    private var timer: Timer?
    private var rotator = DhikrRotator()
    private let defaults = UserDefaults.standard

    func start() {
        UNUserNotificationCenter.current().delegate = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reload),
            name: .niqaaPreferencesChanged,
            object: nil
        )
        reload()
    }

    @objc func reload() {
        timer?.invalidate()
        timer = nil

        let isEnabled = defaults.object(forKey: AppPreferences.dhikrReminderEnabled) as? Bool ?? true
        guard isEnabled else { return }

        let minutes = defaults.double(forKey: AppPreferences.dhikrReminderMinutes)
        let interval = max(minutes > 0 ? minutes : 5, 1) * 60

        requestAuthorization { [weak self] granted in
            guard granted, let self else { return }
            DispatchQueue.main.async {
                self.timer?.invalidate()
                self.timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
                    self?.sendReminder()
                }
            }
        }
    }

    nonisolated
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    private func requestAuthorization(completion: @escaping @Sendable (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            completion(granted)
        }
    }

    private func sendReminder() {
        let entry = rotator.next()
        let mode = defaults.string(forKey: AppPreferences.dhikrMode).flatMap(DhikrMode.init(rawValue:)) ?? .both
        let language = defaults.string(forKey: AppPreferences.language).flatMap(AppLanguage.init(rawValue:)) ?? .system

        let body: String
        switch mode {
        case .arabic:
            body = entry.arabic
        case .english:
            body = entry.english
        case .both:
            body = language.isArabic ? "\(entry.arabic)\n\(entry.english)" : "\(entry.english)\n\(entry.arabic)"
        }

        let content = UNMutableNotificationContent()
        content.title = language.isArabic ? "نقاء المساحة · ذكر" : "Niqaa Space · Dhikr"
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "niqaa-dhikr-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
