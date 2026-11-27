<p align="center">
  <img src="docs/banner.png" alt="PDSTheme — студія тем для Discord" width="100%">
</p>

<h1 align="center">PDSTheme</h1>

<p align="center">
  <b>Створюйте теми для Discord візуально. Одразу бачте результат. Експортуйте чистий CSS.</b><br>
  Зручна стільнична студія для Vencord і Vesktop — знати CSS не обов’язково.
</p>

<p align="center">
  <a href="https://github.com/PrikolProvider/PDSTheme/releases/latest"><img src="https://img.shields.io/github/v/release/PrikolProvider/PDSTheme?style=flat-square&color=fab387&label=release" alt="Останній реліз"></a>
  <img src="https://img.shields.io/badge/platform-Windows%20%7C%20Linux-2dd4bf?style=flat-square" alt="Windows і Linux">
  <img src="https://img.shields.io/badge/python-3.10%2B-3776ab?style=flat-square&logo=python&logoColor=white" alt="Python 3.10+">
  <img src="https://img.shields.io/badge/Qt-6-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Qt 6">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-a3e635?style=flat-square" alt="Ліцензія MIT"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.ru.md">Русский</a> · <b>Українська</b>
</p>

<p align="center">
  <a href="https://github.com/PrikolProvider/PDSTheme/releases/latest"><img src="https://img.shields.io/badge/⬇_Завантажити_для_Windows_і_Linux-fab387?style=for-the-badge&logoColor=1b1b1f" alt="Завантажити"></a>
</p>

---

## ✨ Що таке PDSTheme?

**PDSTheme** — візуальна студія тем для клієнтів Discord на базі **Vencord** і **Vesktop**. Замість того щоб вручну писати сотні рядків CSS, ви налаштовуєте кольори, шрифти, відступи, тло й ефекти у звичайному стільничному застосунку — і одразу бачите результат у живому перегляді Discord.

Коли все виглядає як треба, експортуйте готовий `theme.css`, покладіть його в теку тем і ввімкніть у Discord. Готово.

> **Усе працює локально.** Без акаунта, телеметрії та мережевих запитів. Ваші теми й файли проєктів залишаються на вашому комп’ютері.

---

## 📸 Скриншоти

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/general.png" alt="Загальні налаштування"></td>
    <td width="50%"><img src="docs/screenshots/background.png" alt="Редактор тла"></td>
  </tr>
  <tr>
    <td align="center"><sub><b>Загальні</b> — пресети, палітра й керування проєктом</sub></td>
    <td align="center"><sub><b>Тло</b> — градієнти, зображення та розмиття</sub></td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/shapes.png" alt="Редактор форм" width="92%"><br>
  <sub><b>Форми</b> — радіуси, відступи й геометрія панелей із живим переглядом</sub>
</p>

---

## 🚀 Можливості

| | Можливість | Що робить |
|---|---|---|
| 🎛️ | **6 візуальних редакторів** | Загальні, Типографіка, Кольори, Тло, Форми й Ефекти — кожен куточок теми. |
| 👁️ | **Живий перегляд Discord** | Повний і компактний режими, змінюваний розмір, оновлення на льоту. |
| 🎨 | **8 готових пресетів** | Midnight Tide, Ember, Cyber Lime, Sakura Night, Glacier, Mono, Forest та Amber Noir. |
| 🎲 | **Розумний рандомайзер** | Підбирає гармонійні палітри й ефекти, а не хаотичний набір кольорів. |
| 📤 | **Експорт в один клік** | Копіюйте CSS або зберігайте готовий `theme.css` для Vencord / Vesktop. |
| 💾 | **Файли проєктів** | Зберігайте роботу в переносний `.pds.json` і відкривайте пізніше. |
| 🖼️ | **Фонові зображення** | Картинка вбудовується прямо в CSS — жодних битих посилань. |
| 🧩 | **Власний CSS** | Додавайте свої правила поверх згенерованої теми. |
| 🌍 | **Англійська та російська мови** | Інтерфейс перемикається миттєво в бічній панелі. |
| 🔊 | **Звукові ефекти** | Ненав’язливі звуки інтерфейсу, які можна вимкнути. |
| ⌨️ | **Гарячі клавіші** | `Ctrl+E` — експорт, `Ctrl+R` — випадкова тема, `Ctrl+P` — перегляд. |
| 📦 | **Портативні збірки** | `.exe` для Windows, AppImage, архів і нативні пакети для популярних дистрибутивів. |

---

## 📥 Завантаження та встановлення

Усі файли — у **[останньому релізі](https://github.com/PrikolProvider/PDSTheme/releases/latest)**.

| Платформа | Файл | Примітка |
|---|---|---|
| **Windows 10/11 · x64** | `PDSTheme-1.8.0-windows-x64.exe` | Один портативний файл, встановлення не потрібне. |
| **Linux · будь-який дистрибутив** | `PDSTheme-1.8.0-linux-x86_64.AppImage` | Один файл, без встановлення. |
| **Linux · портативна версія** | `PDSTheme-1.8.0-linux-x86_64.tar.xz` | Розпакуйте будь-де й запускайте. |
| **Debian / Ubuntu** | `PDSTheme-1.8.0-linux-amd64.deb` | Встановлюється в `/opt/pdstheme` + команда `pdstheme`. |
| **Fedora / RHEL / openSUSE** | `PDSTheme-1.8.0-linux-x86_64.rpm` | Встановлюється в `/opt/pdstheme` + команда `pdstheme`. |
| **Arch / Manjaro** | `PDSTheme-1.8.0-linux-x86_64.pkg.tar.zst` | Нативний пакет pacman. |
| **Alpine** | `PDSTheme-1.8.0-linux-x86_64.apk` | Нативний пакет apk. |

Усі збірки — для **x86_64** і потребують **glibc 2.35+** (Ubuntu 22.04 або новіше). Контрольні суми лежать у `SHA256SUMS.txt`.

### Windows

1. Завантажте `PDSTheme-1.8.0-windows-x64.exe`.
2. Запустіть файл. Якщо з’явиться SmartScreen, виберіть **Додаткові відомості → Виконати попри все**.
3. За бажанням закріпіть застосунок на панелі завдань — він повністю портативний.

### Linux — AppImage

```bash
chmod +x PDSTheme-1.8.0-linux-x86_64.AppImage
./PDSTheme-1.8.0-linux-x86_64.AppImage
```

Якщо FUSE не встановлено, запустіть розпаковану версію:

```bash
./PDSTheme-1.8.0-linux-x86_64.AppImage --appimage-extract-and-run
```

### Linux — портативний архів

```bash
tar -xJf PDSTheme-1.8.0-linux-x86_64.tar.xz
cd PDSTheme
./PDSTheme
```

### Linux — нативні пакети

```bash
# Debian / Ubuntu
sudo apt install ./PDSTheme-1.8.0-linux-amd64.deb

# Fedora
sudo dnf install ./PDSTheme-1.8.0-linux-x86_64.rpm
# openSUSE
sudo zypper install ./PDSTheme-1.8.0-linux-x86_64.rpm

# Arch / Manjaro
sudo pacman -U ./PDSTheme-1.8.0-linux-x86_64.pkg.tar.zst

# Alpine
sudo apk add --allow-untrusted ./PDSTheme-1.8.0-linux-x86_64.apk
```

Після встановлення запускайте **PDSTheme** з меню застосунків або командою `pdstheme`.

---

## 🎨 Швидкий старт

1. **Виберіть відправну точку.** Візьміть один із 8 пресетів або натисніть на кубик, щоб отримати випадкову тему.
2. **Налаштуйте під себе.** Пройдіться шістьма розділами: кольори, шрифти, відступи, тло, форми й ефекти.
3. **Подивіться в контексті.** Перемикайтеся між повним і компактним виглядом Discord та змінюйте розмір панелі перегляду.
4. **Експортуйте.** Натисніть `Ctrl+E`, потім **Зберегти .css** (або скопіюйте CSS).
5. **Застосуйте.** Покладіть файл у теку тем клієнта й увімкніть тему в налаштуваннях.

### Куди класти експортовану тему

| Клієнт | Windows | Linux |
|---|---|---|
| **Vencord** | `%APPDATA%\Vencord\themes\` | `~/.config/Vencord/themes/` |
| **Vesktop** | `%APPDATA%\vesktop\themes\` | `~/.config/vesktop/themes/` |

Потім відкрийте **Налаштування → Теми** у Vencord або Vesktop, оновіть список і ввімкніть свою тему. Точну теку також показано у вікні експорту.

> **Порада:** зберігайте файл проєкту `.pds.json` поруч з експортованим CSS. Пізніше ви зможете відкрити його, змінити кілька значень і знову експортувати — без роботи з нуля.

---

## ⌨️ Гарячі клавіші

| Комбінація | Дія |
|---|---|
| `Ctrl+E` | Відкрити вікно експорту CSS |
| `Ctrl+R` | Згенерувати випадкову тему |
| `Ctrl+P` | Показати / приховати панель перегляду |

---

## 🛠️ Збірка з вихідного коду

### Вимоги

- Python **3.10+**
- Графічна сесія (Windows, Linux/X11 або Wayland)
- Лише для Linux: стандартні бібліотеки Qt (`libxkbcommon`, `libGL`, `fontconfig`, `libdbus`)

### Запуск застосунку

```bash
git clone https://github.com/PrikolProvider/PDSTheme.git
cd PDSTheme

python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate

pip install -r requirements.txt
python run.py
```

### Збірка автономного бандла

```bash
pip install pyinstaller

# Linux: збірка в теку (onedir)
python -m PyInstaller --noconfirm --clean PDSTheme.spec

# Windows: один виконуваний файл
python -m PyInstaller --noconfirm --clean packaging/PDSTheme-onefile.spec
```

Результат з’явиться в `build/dist/`.

### Пакування для Linux

```bash
VERSION=1.8.0 packaging/build-linux.sh
```

Скрипт створює архів, `.deb`, `.rpm`, `.pkg.tar.zst` і `.apk` у `build/release/`. Якщо в `PATH` є `appimagetool`, збереться ще й AppImage. За пакування відповідає [nfpm](https://nfpm.goreleaser.com/).

Релізи збираються автоматично в GitHub Actions під час пушу тегу `v*` — див. [`.github/workflows/build.yml`](.github/workflows/build.yml).

---

## 🗂️ Структура проєкту

```
PDSTheme/
├── run.py                  # Точка входу
├── pds/                    # Python-бекенд
│   ├── app.py              # Запуск застосунку Qt
│   ├── backend.py          # Стан, перегляд, імпорт/експорт
│   ├── cssgen.py           # Генератор CSS для Discord
│   ├── presets.py          # Вбудовані теми
│   ├── i18n.py             # Завантаження перекладів
│   └── sound.py            # Звуки інтерфейсу
├── qml/                    # Інтерфейс на Qt Quick
│   ├── Main.qml            # Вікно, діалоги, гарячі клавіші
│   ├── Sidebar.qml
│   ├── PreviewPanel.qml
│   ├── pages/              # Загальні, Типографіка, Кольори, …
│   └── components/         # Перевикористовувані контроли
├── i18n/                   # en.json, ru.json
├── assets/                 # Іконка, шрифти, звуки
├── packaging/              # Spec-файли, desktop-файл, іконки, nfpm
├── docs/                   # Банер і скриншоти
└── .github/workflows/      # CI: релізи для Windows і Linux
```

### Технології

- **Python 3** + **PySide6 / Qt 6** та інтерфейс на QML
- **PyInstaller** для портативних збірок під Windows і Linux
- **nfpm** + **AppImage** для нативного пакування під Linux
- **GitHub Actions** для відтворюваних релізів за тегами

---

## ❓ Вирішення проблем

<details>
<summary><b>AppImage не запускається</b></summary>

Можливо, у системі немає FUSE. Встановіть `libfuse2` (Debian/Ubuntu) або запустіть AppImage з прапорцем `--appimage-extract-and-run`.
</details>

<details>
<summary><b>Windows показує «Невідомий видавець»</b></summary>

Виконуваний файл не підписано цифровим підписом. Натисніть **Додаткові відомості → Виконати попри все**. Завантажене можна звірити з `SHA256SUMS.txt`.
</details>

<details>
<summary><b>Після оновлення Discord тема виглядає частково</b></summary>

Discord час від часу змінює внутрішні назви класів. Оновіть PDSTheme, експортуйте тему заново або додайте невелике виправлення в полі **Власний CSS**.
</details>

<details>
<summary><b>Зникло фонове зображення в експортованій темі</b></summary>

Перед експортом увімкніть вбудовування фонового зображення. Тоді PDSTheme запише картинку в CSS як data URI, і тема залишиться самодостатньою.
</details>

<details>
<summary><b>Де зберігаються мої проєкти?</b></summary>

Там, куди ви їх зберегли. PDSTheme нічого не завантажує в мережу: використовуйте **Зберегти проєкт**, щоб отримати файл `.pds.json`, який можна перенести на інший комп’ютер.
</details>

---

## 🤝 Участь у розробці

Ідеї, повідомлення про помилки та pull request’и вітаються!

1. Зробіть форк репозиторію й створіть гілку під свою функцію.
2. Дотримуйтеся наявного стилю коду та перевірте зміни через `python run.py`.
3. Відкрийте pull request і опишіть, **що** змінилося та **чому**.

Не знаєте, з чого почати? Створіть issue — особливо корисні відгуки про пресети, переклади та сумісність із CSS Discord.

---

## 📄 Ліцензія

Проєкт поширюється за [ліцензією MIT](LICENSE). Ви можете вільно використовувати, змінювати й поширювати PDSTheme, зокрема в комерційних проєктах.

Вбудований шрифт **JetBrains Mono Nerd Font** поширюється за [SIL Open Font License 1.1](https://github.com/ryanoasis/nerd-fonts/blob/master/LICENSE).

---

<p align="center">
  <sub>Зроблено з Qt 6, PySide6 і великою любов’ю до CSS — <a href="https://github.com/PrikolProvider">PrikolProvider</a>.</sub><br><br>
  <a href="https://github.com/PrikolProvider/PDSTheme/stargazers"><img src="https://img.shields.io/github/stars/PrikolProvider/PDSTheme?style=social" alt="Поставити зірку PDSTheme"></a>
</p>
