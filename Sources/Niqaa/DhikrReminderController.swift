import Foundation
@preconcurrency import UserNotifications

enum AppPreferences {
    static let language = "NiqaaSpace.Language"
    static let history = "NiqaaSpace.History"
    static let exclusions = "NiqaaSpace.Exclusions"
    static let dhikrEnabled = "NiqaaSpace.Dhikr.Enabled"
    static let dhikrInterval = "NiqaaSpace.Dhikr.Interval"
    static let dhikrMode = "NiqaaSpace.Dhikr.Mode"
    static let dhikrReminderEnabled = "NiqaaSpace.Dhikr.Reminder.Enabled"
    static let dhikrReminderMinutes = "NiqaaSpace.Dhikr.Reminder.Minutes"
    static let dhikrSoundEnabled = "NiqaaSpace.Dhikr.Sound.Enabled"
    static let showMenuBarSpace = "NiqaaSpace.ShowMenuBarSpace"
    static let globalHotkeyEnabled = "NiqaaSpace.GlobalHotkey.Enabled"
    static let autoScan = "NiqaaSpace.AutoScan"
    static let cleanupPreference = "NiqaaSpace.Cleanup.Preference"
    static let lowDiskAlert = "NiqaaSpace.LowDiskAlert"
    static let dhikrSchedule = "NiqaaSpace.Dhikr.Schedule"
    static let prayerTimesEnabled = "NiqaaSpace.PrayerTimes.Enabled"
    static let prayerCity = "NiqaaSpace.PrayerTimes.City"
    static let prayerReminderEnabled = "NiqaaSpace.PrayerTimes.Reminder.Enabled"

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
        ("سبحانك اللهم وبحمدك، أشهد أن لا إله إلا أنت", "Glory and praise be to You, O Allah; I bear witness there is no god but You"),
        ("سبحان الله وبحمده عدد خلقه ورضا نفسه وزنة عرشه ومداد كلماته", "Glory and praise be to Allah, as many times as the number of His creation, in accordance with His pleasure, equal to the weight of His Throne, and the ink of His words"),
        ("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير", "There is no god but Allah alone, with no partner; to Him belongs the dominion and praise, and He has power over all things"),
        ("اللهم إني أسألك علمًا نافعًا، ورزقًا طيبًا، وعملًا متقبلًا", "O Allah, I ask You for beneficial knowledge, good provision, and accepted deeds"),
        ("يا مقلب القلوب والأبصار ثبت قلبي على طاعتك", "O Turner of hearts and sights, keep my heart firm upon Your obedience"),
        ("اللهم إني أعوذ بك من زوال نعمتك، وتحول عافيتك، وفجاءة نقمتك، وجميع سخطك", "O Allah, I seek refuge in You from the withdrawal of Your blessing, the loss of well-being, the sudden onset of Your wrath, and all Your displeasure"),
        ("اللهم إنك عفو كريم تحب العفو فاعف عني", "O Allah, You are Pardoning, Generous, and love to pardon, so pardon me"),
        ("اللهم يسر لي الخير حيث كان ثم ارضني به", "O Allah, facilitate good for me wherever it may be, then make me content with it"),
        ("اللهم إني أسألك البركة في أهلي ومالي وعملي", "O Allah, I ask You for blessing in my family, wealth, and work"),
        ("رب أنزلني منزلًا مباركًا وأنت خير المنزلين", "My Lord, settle me in a blessed landing place, for You are the best to settle us"),
        ("ربنا هب لنا من أزواجنا وذرياتنا قرة أعين واجعلنا للمتقين إمامًا", "Our Lord, grant us from among our spouses and offspring comfort to our eyes and make us leaders for the righteous"),
        ("اللهم إني أعوذ بك من جهد البلاء، ودرك الشقاء، وسوء القضاء، وشماتة الأعداء", "O Allah, I seek refuge in You from severe trials, the clutches of misery, an evil decree, and the malicious joy of enemies"),
        ("اللهم حبب إلينا الإيمان وزينه في قلوبنا", "O Allah, make faith dear to us and beautify it in our hearts"),
        ("اللهم اجعلنا هداة مهتدين غير ضالين ولا مضلين", "O Allah, make us guides who are rightly guided, neither going astray nor leading others astray"),
        ("اللهم قنعني بما رزقتني وبارك لي فيه", "O Allah, make me content with what You have provided me and bless it for me"),
        ("اللهم إني أسألك خير المسألة وخير الدعاء وخير النجاح", "O Allah, I ask You for the best request, the best supplication, and the best success"),
        ("اللهم ألف بين قلوبنا وأصلح ذات بيننا", "O Allah, reconcile our hearts and make peace between us"),
        ("اللهم إني أعوذ بك من شر ما عملت ومن شر ما لم أعمل", "O Allah, I seek refuge in You from the evil of what I have done and what I have not done"),
        ("اللهم إني أسألك إيمانًا دائمًا وقلبًا خاشعًا", "O Allah, I ask You for enduring faith and a humble heart"),
        ("اللهم اجعلني صبورًا واجعلني شكورًا", "O Allah, make me patient and make me grateful"),
        ("اللهم اجعلني في عيني صغيرًا وفي أعين الناس كبيرًا", "O Allah, make me humble in my own eyes and honorable in the eyes of others"),
        ("سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر", "Glory be to Allah, all praise belongs to Allah, there is no god but Allah, and Allah is the Greatest"),
        ("لا إله إلا أنت سبحانك إني كنت من الظالمين", "There is no god but You, glory be to You; indeed, I have been of the wrongdoers"),
        ("اللهم إني أسألك الثبات في الأمر، والعزيمة على الرشد", "O Allah, I ask You for steadfastness in all affairs and resolve for right guidance"),
        ("اللهم احفظ بلادنا وبارك في أرزاقنا", "O Allah, protect our homeland and bless our sustenance"),
        ("اللهم اشفِ مرضانا وعافِ مبتلانا وارحم موتانا", "O Allah, heal our sick, relieve our afflicted, and have mercy on our deceased"),
        ("ربنا لا تزغ قلوبنا بعد إذ هديتنا وهب لنا من لدنك رحمة", "Our Lord, let not our hearts deviate after You have guided us, and grant us mercy from Yourself"),
        ("اللهم املأ قلوبنا نورًا ويقينًا وسكينة", "O Allah, fill our hearts with light, certainty, and serenity"),
        ("اللهم إني أعوذ بك من قهر الرجال وغلبة الدين", "O Allah, I seek refuge in You from the burden of debt and the oppression of men"),
        ("اللهم إني أسألك العافية في ديني ودنياي وأهلي ومالي", "O Allah, I ask You for well-being in my religion, worldly life, family, and wealth"),
        ("اللهم استر عوراتي وآمن روعاتي", "O Allah, conceal my faults and calm my fears"),
        ("اللهم احفظني من فوقي وأعوذ بعظمتك أن أغتال من تحتي", "O Allah, protect me from above, and I seek refuge in Your greatness from being struck from beneath"),
        ("اللهم إني أسألك الفردوس الأعلى من الجنة", "O Allah, I ask You for Al-Firdaws, the highest rank of Paradise"),
        ("اللهم أجرني من النار", "O Allah, save me from the Fire"),
        ("اللهم اجعلني من الذاكرين لك كثيرًا والذاكرات", "O Allah, make me among the men and women who remember You often"),
        ("اللهم أصلح لي ديني الذي هو عصمة أمري", "O Allah, set right for me my religion which is the safeguard of my affairs"),
        ("اللهم أصلح لي دنياي التي فيها معاشي", "O Allah, set right for me my worldly life in which is my livelihood"),
        ("اللهم أصلح لي آخرتي التي فيها معادي", "O Allah, set right for me my Hereafter to which is my return"),
        ("اللهم اجعل الحياة زيادة لي في كل خير", "O Allah, make life an increase for me in every good"),
        ("اللهم اجعل الموت راحة لي من كل شر", "O Allah, make death a relief for me from every evil"),
        ("اللهم إني أعوذ بك من علم لا ينفع، وقلب لا يخشع، ودعاء لا يستجاب له", "O Allah, I seek refuge in You from knowledge that does not benefit, a heart that does not fear, and a prayer that is not answered"),
        ("اللهم أعطنا ولا تحرمنا، وزدنا ولا تنقصنا", "O Allah, grant us and do not withhold from us, increase us and do not diminish us"),
        ("اللهم اختم بالصالحات أعمالنا", "O Allah, seal our deeds with righteous endings"),
        ("اللهم يسر أمورنا واشرح صدورنا", "O Allah, ease our affairs and expand our chests"),
        ("اللهم بارك لنا في أسماعنا وأبصارنا وقواتنا", "O Allah, bless us in our hearing, our sight, and our strength"),
        ("ربنا وسعت كل شيء رحمة وعلمًا فاغفر للذين تابوا", "Our Lord, You have encompassed all things in mercy and knowledge, so forgive those who repent"),
        ("اللهم إني أسألك حبك وحب من يحبك وحب كل عمل يقربني إلى حبك", "O Allah, I ask You for Your love, the love of those who love You, and the love of every deed that brings me closer to Your love"),
        ("اللهم انصر الحق وأهله في كل مكان", "O Allah, grant victory to truth and its people everywhere"),
        ("رب أوزعني أن أشكر نعمتك التي أنعمت علي وعلى والدي", "My Lord, enable me to be grateful for Your favor which You have bestowed upon me and upon my parents"),
        ("اللهم أدخلنا مدخل صدق وأخرجنا مخرج صدق واجعل لنا من لدنك سلطانًا نصيرًا", "Our Lord, cause us to enter a sound entrance and exit a sound exit, and grant us from Yourself a supporting authority"),
        ("اللهم إنا نسألك من الخير كله عاجله وآجله", "O Allah, we ask You for all good, both now and in the future"),
        ("اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور", "O Allah, by You we enter the morning, by You we enter the evening, by You we live, by You we die, and to You is the resurrection"),
        ("اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير", "O Allah, by You we enter the evening, by You we enter the morning, by You we live, by You we die, and to You is the final return"),
        ("أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له", "We have entered the morning and the kingdom belongs to Allah; all praise is for Allah; there is no god but Allah alone, with no partner"),
        ("أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له", "We have entered the evening and the kingdom belongs to Allah; all praise is for Allah; there is no god but Allah alone, with no partner"),
        ("أصبحنا على فطرة الإسلام وعلى كلمة الإخلاص وعلى دين نبينا محمد ﷺ", "We have entered the morning upon the natural disposition of Islam, the word of sincere faith, and the religion of our Prophet Muhammad"),
        ("اللهم ما أصبح بي من نعمة أو بأحد من خلقك فمنك وحدك لا شريك لك، فلك الحمد ولك الشكر", "O Allah, whatever blessing I or any of Your creation have entered the morning with is from You alone with no partner; so to You belongs all praise and gratitude"),
        ("اللهم ما أمسى بي من نعمة أو بأحد من خلقك فمنك وحدك لا شريك لك، فلك الحمد ولك الشكر", "O Allah, whatever blessing I or any of Your creation have entered the evening with is from You alone with no partner; so to You belongs all praise and gratitude"),
        ("اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري", "O Allah, grant well-being to my body; O Allah, grant well-being to my hearing; O Allah, grant well-being to my sight"),
        ("اللهم إني أعوذ بك من الكفر والفقر، وأعوذ بك من عذاب القبر", "O Allah, I seek refuge in You from disbelief and poverty, and I seek refuge in You from the punishment of the grave"),
        ("بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم", "In the name of Allah, with Whose name nothing can cause harm in the earth or in the heavens, and He is the All-Hearing, All-Knowing"),
        ("أعوذ بكلمات الله التامات من شر ما خلق", "I seek refuge in the perfect words of Allah from the evil of what He has created"),
        ("حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم", "Allah is sufficient for me; there is no god but Him; upon Him I have relied, and He is the Lord of the Great Throne"),
        ("يا ودود يا ذا العرش المجيد، يا فعال لما تريد", "O Loving One, Lord of the Glorious Throne, O Doer of whatever You will"),
        ("اللهم إني أسألك بنور وجهك الذي أشرقت له الظلمات", "O Allah, I ask You by the light of Your Countenance that has illuminated all darkness"),
        ("اللهم اجعل لي في قلبي نورًا، وفي لساني نورًا، وفي سمعي نورًا، وفي بصري نورًا", "O Allah, place light in my heart, light on my tongue, light in my hearing, and light in my sight"),
        ("اللهم اجعل من فوقي نورًا ومن تحتي نورًا، وأعظم لي نورًا", "O Allah, place light above me and light below me, and magnify light for me"),
        ("اللهم ارزقنا شفاعة نبينا محمد ﷺ", "O Allah, bless us with the intercession of our Prophet Muhammad"),
        ("اللهم باعد بيني وبين خطاياي كما باعدت بين المشرق والمغرب", "O Allah, distance me from my sins as You have distanced the East from the West"),
        ("اللهم نقني من خطاياي كما ينقى الثوب الأبيض من الدنس", "O Allah, purify me from my sins as a white garment is purified from dirt"),
        ("اللهم اغسلني من خطاياي بالثلج والماء والبرد", "O Allah, wash away my sins with snow, water, and hail"),
        ("اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت", "O Allah, You are my Lord; there is no god but You; You created me and I am Your servant, and I abide by Your covenant as best I can"),
        ("أبوء لك بنعمتك علي وأبوء بذنبي فاغفر لي فإنه لا يغفر الذنوب إلا أنت", "I acknowledge before You Your favor upon me, and I acknowledge my sin; so forgive me, for none forgives sins except You"),
        ("رب اغفر وارحم وأنت خير الراحمين", "My Lord, forgive and have mercy, for You are the best of the merciful"),
        ("رب لا تذرني فردًا وأنت خير الوارثين", "My Lord, leave me not alone, and You are the best of inheritors"),
        ("رب إني لما أنزلت إلي من خير فقير", "My Lord, indeed I am in desperate need of whatever good You would send down to me"),
        ("رب ابنِ لي عندك بيتًا في الجنة", "My Lord, build for me near You a home in Paradise"),
        ("ربنا أفرغ علينا صبرًا وتوفنا مسلمين", "Our Lord, pour out upon us patience and let us die as Muslims"),
        ("ربنا لا تؤاخذنا إن نسينا أو أخطأنا", "Our Lord, do not hold us accountable if we forget or make a mistake"),
        ("ربنا ولا تحمل علينا إصرًا كما حملته على الذين من قبلنا", "Our Lord, lay not upon us a burden like that which You laid upon those before us"),
        ("ربنا ولا تحملنا ما لا طاقة لنا به، واعف عنا واغفر لنا وارحمنا", "Our Lord, burden us not with that which we have no ability to bear; and pardon us, forgive us, and have mercy upon us"),
        ("اللهم إني أسألك الثبات عند السؤال", "O Allah, I ask You for steadfastness when questioned"),
        ("اللهم أظلنا تحت ظل عرشك يوم لا ظل إلا ظلك", "O Allah, shade us beneath the shade of Your Throne on the Day when there is no shade but Yours"),
        ("اللهم اجعلنا من ورثة جنة النعيم", "O Allah, make us inheritors of the Garden of Delight"),
        ("اللهم فرج هم المهمومين، ونفس كرب المكروبين، واقضِ الدين عن المدينين", "O Allah, relieve the distress of those in hardship, dispel the grief of the afflicted, and settle the debts of those in debt"),
        ("اللهم إني أسألك حسن الخاتمة والتوفيق لما تحب وترضى", "O Allah, I ask You for a good end and success in what You love and are pleased with"),
        ("اللهم يسر حسابنا ويمّن كتابنا وثبت على الصراط أقدامنا", "O Allah, ease our account, place our record in our right hand, and make our feet firm on the Bridge"),
        ("اللهم ارزقنا الإخلاص في القول والعمل", "O Allah, grant us sincerity in speech and deed"),
        ("اللهم إنا نعوذ بك أن نشرك بك شيئًا نعلمه، ونستغفرك لما لا نعلمه", "O Allah, we seek refuge in You from associating anything with You knowingly, and we ask Your forgiveness for what we do not know"),
        ("اللهم إني أعوذ بك من وسواس الصدر وشتات الأمر", "O Allah, I seek refuge in You from whisperings in the chest and dispersion of affairs"),
        ("اللهم اهدني لأحسن الأخلاق لا يهدي لأحسنها إلا أنت", "O Allah, guide me to the best character; none can guide to the best of it except You"),
        ("اللهم لبيك لا شريك لك لبيك، إن الحمد والنعمة لك والملك", "Here I am, O Allah, here I am; You have no partner; all praise, grace, and sovereignty belong to You"),
        ("اللهم لا تحرمنا خير ما عندك بشر ما عندنا", "O Allah, do not withhold the good You possess because of the evil we carry"),
        ("اللهم اغفر لنا ما قدمنا وما أخرنا وما أسررنا وما أعلنا", "O Allah, forgive us what we have sent forward and delayed, what we kept secret and proclaimed"),
        ("ربنا آمنا بما أنزلت واتبعنا الرسول فاكتبنا مع الشاهدين", "Our Lord, we have believed in what You revealed and followed the Messenger, so register us among the witnesses"),
        ("ربنا أتمم لنا نورنا واغفر لنا إنك على كل شيء قدير", "Our Lord, perfect for us our light and forgive us; indeed, You have power over all things"),
        ("اللهم قني عذابك يوم تبعث عبادك", "O Allah, protect me from Your punishment on the Day You resurrect Your servants"),
        ("الحمد لله الذي أطعمنا وسقانا وكفانا وآوانا", "Praise be to Allah Who fed us, gave us drink, sufficed us, and sheltered us"),
        ("الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور", "Praise be to Allah Who gave us life after causing us to die, and to Him is the resurrection"),
        ("اللهم إني أسألك صدق التوكل عليك وحسن الظن بك", "O Allah, I ask You for true reliance upon You and good thoughts of You"),
        ("اللهم ارزقنا توبة نصوحًا قبل الموت", "O Allah, grant us sincere repentance before death")
    ]

    static func entriesForCurrentTime(scheduleMode: String = "timeOfDay") -> [(arabic: String, english: String)] {
        guard scheduleMode == "timeOfDay" else { return entries }
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 4 && hour < 12 {
            let morning = entries.filter { $0.arabic.contains("أصبح") || $0.arabic.contains("صباح") }
            return morning.isEmpty ? entries : morning + entries.filter { $0.arabic.contains("اللهم") }
        } else if hour >= 15 && hour < 20 {
            let evening = entries.filter { $0.arabic.contains("أمس") || $0.arabic.contains("مساء") }
            return evening.isEmpty ? entries : evening + entries.filter { $0.arabic.contains("أستغفر") }
        } else if hour >= 20 || hour < 4 {
            let night = entries.filter { $0.arabic.contains("جنبي") || $0.arabic.contains("أماتنا") || $0.arabic.contains("توفني") || $0.arabic.contains("عذابك") || $0.arabic.contains("آوانا") }
            return night.isEmpty ? entries : night
        }
        return entries
    }
}

struct DhikrRotator: Sendable {
    private var queue: [(arabic: String, english: String)] = []
    private var lastArabic: String?

    mutating func next() -> (arabic: String, english: String) {
        let mode = UserDefaults.standard.string(forKey: AppPreferences.dhikrSchedule) ?? "timeOfDay"
        if queue.isEmpty {
            queue = DhikrLibrary.entriesForCurrentTime(scheduleMode: mode).shuffled()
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

        requestAuthorization { [weak self] granted in
            guard granted, let self else { return }

            let isDhikrEnabled = self.defaults.object(forKey: AppPreferences.dhikrReminderEnabled) as? Bool ?? true
            if isDhikrEnabled {
                let minutes = self.defaults.double(forKey: AppPreferences.dhikrReminderMinutes)
                let interval = max(minutes > 0 ? minutes : 5, 1) * 60
                self.scheduleUpcomingReminders(interval: interval)

                DispatchQueue.main.async {
                    self.timer?.invalidate()
                    self.timer = Timer.scheduledTimer(withTimeInterval: interval * 5, repeats: true) { [weak self] _ in
                        self?.scheduleUpcomingReminders(interval: interval)
                    }
                }
            } else {
                self.clearDhikrReminders()
            }

            let isPrayerEnabled = self.defaults.bool(forKey: AppPreferences.prayerTimesEnabled)
            let isPrayerReminderEnabled = self.defaults.bool(forKey: AppPreferences.prayerReminderEnabled)
            if isPrayerEnabled && isPrayerReminderEnabled {
                self.schedulePrayerReminders()
            } else {
                self.clearPrayerReminders()
            }
        }
    }

    nonisolated
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        let soundEnabled = UserDefaults.standard.bool(forKey: AppPreferences.dhikrSoundEnabled)
        return soundEnabled ? [.banner, .sound] : [.banner]
    }

    private func requestAuthorization(completion: @escaping @Sendable (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            completion(granted)
        }
    }

    private func clearDhikrReminders() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let dhikrIds = requests.filter { $0.identifier.hasPrefix("niqaa-dhikr-") }.map { $0.identifier }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: dhikrIds)
        }
    }

    private func clearPrayerReminders() {
        let prayerIds = ["fajr", "dhuhr", "asr", "maghrib", "isha"].map { "niqaa-prayer-\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: prayerIds)
    }

    private func scheduleUpcomingReminders(interval: TimeInterval) {
        clearDhikrReminders()
        let center = UNUserNotificationCenter.current()

        let mode = defaults.string(forKey: AppPreferences.dhikrMode).flatMap(DhikrMode.init(rawValue:)) ?? .both
        let language = defaults.string(forKey: AppPreferences.language).flatMap(AppLanguage.init(rawValue:)) ?? .system
        let soundEnabled = defaults.bool(forKey: AppPreferences.dhikrSoundEnabled)

        for i in 1...10 {
            let entry = rotator.next()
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
            content.title = language.isArabic ? "نقاء · ذكر" : "Niqaa · Dhikr"
            content.body = body
            content.sound = soundEnabled ? .default : nil

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval * Double(i), repeats: false)
            let request = UNNotificationRequest(
                identifier: "niqaa-dhikr-\(i)-\(UUID().uuidString)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    private func schedulePrayerReminders() {
        clearPrayerReminders()
        let center = UNUserNotificationCenter.current()

        let cityId = defaults.string(forKey: AppPreferences.prayerCity) ?? "riyadh"
        let city = PrayerCity.city(byId: cityId)
        let todayTimes = PrayerTimesEngine.calculate(for: city, date: Date())
        let language = defaults.string(forKey: AppPreferences.language).flatMap(AppLanguage.init(rawValue:)) ?? .system
        let soundEnabled = defaults.bool(forKey: AppPreferences.dhikrSoundEnabled)

        let prayers: [(name: PrayerName, ar: String, en: String)] = [
            (.fajr, "الفجر", "Fajr"),
            (.dhuhr, "الظهر", "Dhuhr"),
            (.asr, "العصر", "Asr"),
            (.maghrib, "المغرب", "Maghrib"),
            (.isha, "العشاء", "Isha")
        ]

        let now = Date()
        let cal = Calendar(identifier: .gregorian)

        for p in prayers {
            let pDate = todayTimes.time(for: p.name)
            guard pDate > now else { continue }

            let content = UNMutableNotificationContent()
            content.title = language.isArabic ? "نقاء · مواقيت الصلاة" : "Niqaa · Prayer Times"
            content.body = language.isArabic ? "حان الآن وقت صلاة \(p.ar)" : "It is now time for \(p.en) prayer"
            content.sound = soundEnabled ? .default : nil

            let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: pDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(
                identifier: "niqaa-prayer-\(p.name.rawValue)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
}
