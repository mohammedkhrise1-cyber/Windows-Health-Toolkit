# 🛠️ Windows Health & Maintenance Toolkit (Win 10 / 11)

[![OS](https://img.shields.io/badge/OS-Windows%2010%20%7C%2011-0078D6?logo=windows&logoColor=white)](#)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207%2B-5391FE?logo=powershell&logoColor=white)](#)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

🌐 **اللغة / Language:** [العربية](#-النسخة-العربية) | [English](#-english-version)

---

## 🇸🇦 النسخة العربية

> **أداة مفتوحة المصدر ومجانية بالكامل** لصيانة وفحص صحة أجهزة **ويندوز 10 و 11** باستخدام **أدوات مايكروسوفت الرسمية المدمجة فقط** — بدون برامج خارجية، بدون إعلانات، وبدون المساس بملفاتك الشخصية.

### 🚀 طريقة التشغيل (3 خطوات بس)
1. اضغط على الزر الأخضر **Code** بالأعلى ثم اختر **Download ZIP**.
2. فك الضغط عن المجلد على جهازك.
3. اضغط **دبل كليك** على ملف **`Run-Toolkit.bat`** ووافق على رسالة الصلاحية (**Yes**).

رح يبدأ السكربت بالفحص والتنظيف تلقائياً، ولما يخلص رح يحفظلك تقرير كامل باسم `Windows-Health-Report.txt` على سطح المكتب.

### ✨ ماذا يفعل السكربت؟
1. **فحص صحة العتاد (Hardware Health):** قراءة بيانات **SMART** للقرص (الحالة، الحرارة، نسبة التآكل `Wear %`، ساعات التشغيل) وفحص **صحة بطارية اللابتوب** تلقائياً.
2. **تنظيف آمن للملفات المؤقتة والشبكة:** تنظيف `%TEMP%` و `C:\Windows\Temp` وكاش تحديثات ويندوز وكاش الـ DNS، مع سؤالك (`Y/N`) قبل إفراغ سلة المهملات.
3. **فحص سلامة جميع الأقراص (`chkdsk /scan`):** يكتشف أقراص NTFS الداخلية تلقائياً ويفحصها أونلاين بدون إعادة تشغيل.
4. **إصلاح ملفات النظام (`DISM` + `SFC`):** فحص وإصلاح صورة ويندوز وملفات النظام التالفة تلقائياً.
5. **تحسين ذكي للـ SSD فقط (`TRIM`):** يميّز بين **SSD** و **HDD**، ويشغّل `TRIM` على الـ SSD فقط.
6. **توفير مساحة اختياري (`Hibernate`):** يعرض حجم ملف `hiberfil.sys` ويسألك (`Y/N`) قبل تعطيله.
7. **حماية ضد التجمّد (`QuickEdit Lock`):** يمنع توقف الشاشة السوداء إذا ضغطت بالماوس جواها بالغلط.

### 🔒 الأمان والشفافية
- لا يحمّل أي ملفات من الإنترنت ولا يعدّل إعدادات خطيرة في الريجستري.
- **لا يقرب نهائياً من ملفاتك الشخصية** (الصور، المستندات، سطح المكتب، المتصفحات).
- الكود بالكامل مفتوح المصدر داخل `Windows-Health-Toolkit.ps1` وتقدر تقرأه سطراً بسطر قبل التشغيل.

### ❓ أسئلة شائعة
- **كم يستغرق السكربت؟** عادةً بين **5 إلى 12 دقيقة** حسب سرعة القرص وحالة النظام.
- **هل يعمل على ويندوز 10 و 11؟** نعم، متوافق تماماً مع ويندوز 10 و 11.
- **هل أحتاج لإعادة تشغيل الجهاز؟** يُنصح بإعادة التشغيل مرة واحدة بعد الانتهاء.

---

## 🇬🇧 English Version

> **A free, transparent, open-source PowerShell toolkit** for inspecting hardware health, cleaning temporary files, repairing Windows system files, and optimizing SSDs on **Windows 10 & 11** using **100% official built-in Microsoft utilities** — no third-party bloatware, no ads, and zero access to your personal files.

### 🚀 How to Run (3 Simple Steps)
1. Click the green **Code** button above and select **Download ZIP**.
2. Extract the folder on your PC.
3. **Double-click `Run-Toolkit.bat`** and click **Yes** on the Administrator prompt.

The toolkit will run automatically and save a full summary report (`Windows-Health-Report.txt`) to your Desktop when finished.

### ✨ What It Does
1. **Hardware Health Diagnostics:** Reads **SMART** drive stats (health, temperature, `Wear %`, power-on hours) and checks **laptop battery health %** automatically.
2. **Safe Temp & Network Cleanup:** Cleans `%TEMP%`, `C:\Windows\Temp`, Windows Update cache, and DNS cache, with a (`Y/N`) prompt before emptying the Recycle Bin.
3. **Auto Online NTFS Scan (`chkdsk /scan`):** Automatically detects and scans all internal NTFS drives without needing a reboot.
4. **Windows System Repair (`DISM` + `SFC`):** Repairs the Windows system image and replaces corrupted system files.
5. **Smart SSD-Only Optimization (`TRIM`):** Automatically distinguishes between **SSD** and **HDD** drives and runs `TRIM` on SSDs only.
6. **Optional Hibernation Cleanup:** Shows `hiberfil.sys` size and asks (`Y/N`) before disabling Hibernation.
7. **Anti-Freeze Protection (`QuickEdit Lock`):** Prevents accidental mouse clicks from pausing the console window.

### 🔒 Safety & Transparency
- Downloads nothing from the internet and makes no risky registry changes.
- **Never touches personal files** (Photos, Documents, Desktop, or Browsers).
- 100% open-source inside `Windows-Health-Toolkit.ps1` so you can inspect every line before running it.

### ❓ FAQ
- **How long does it take?** Usually **5 to 12 minutes** depending on drive speed and system state.
- **Does it work on Windows 10 & 11?** Yes, fully compatible with both.
- **Should I restart afterward?** Yes, restarting once after completion is recommended.

---

## 👨‍💻 Author & License
Created by **Mohammed Khrees** — licensed under the [MIT License](LICENSE).