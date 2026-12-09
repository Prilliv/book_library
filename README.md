# Практична робота 10 (Частина 1): Книжкова бібліотека (SQLite)

**Дисципліна:** Програмування для мобільних платформ  
**Тема:** Робота з SQLite, Hive та файлами  
**Варіант:** 1 — Книжкова бібліотека (SQLite)

## Опис

Flutter-додаток для управління особистою бібліотекою книг з використанням SQLite (пакет `sqflite`).

### Реалізовано

#### 1. База даних (2 бали)
- `DatabaseHelper` з методами:
  - `initDB()` — ініціалізація бази даних
  - `createDB()` — створення таблиці `books`
  - Індекс на полі `author` для швидкого пошуку

#### 2. CRUD операції (2 бали)
- **Create** — додати книгу (`insertBook`)
- **Read** — отримати всі книги (`getAllBooks`)
- **Update** — оновити статус прочитання (`updateReadStatus`)
- **Delete** — видалити книгу (`deleteBook`)

#### 3. Пошук та фільтрація (1 бал)
- Пошук книг за автором (`searchByAuthor` / `searchAndFilter`)
- Фільтр прочитаних / непрочитаних
- Сортування за датою додавання (DESC за замовчуванням)

#### 4. UI
- Список книг (`ListView`)
- Форма додавання книги
- Кнопка зміни статусу прочитання (tap або меню)
- Статистика: всього / прочитано / непрочитано

---

## Структура проєкту

```
lib/
├── main.dart                 # Точка входу
├── models/
│   └── book.dart             # Модель Book
├── database/
│   └── database_helper.dart  # DatabaseHelper + CRUD + пошук
└── screens/
    ├── home_screen.dart      # Головний екран (список + статистика + фільтри)
    └── add_book_screen.dart  # Форма додавання книги
```

---

## Як запустити проєкт

### 1. Вимоги
- Flutter SDK 3.0+
- Android Studio / VS Code з плагіном Flutter
- Емулятор Android або фізичний пристрій

### 2. Підготовка проєкту (рекомендовано)

Якщо після розпакування відсутні деякі платформні файли (іконки, gradle wrapper тощо), виконайте:

```bash
cd book_library
flutter create . --project-name book_library
```

Це доповнить проєкт стандартними файлами Android/iOS і **не перезапише** код у `lib/`.

### 3. Встановлення залежностей

```bash
flutter pub get
```

### 4. Запуск

```bash
# На емуляторі / підключеному пристрої
flutter run

# Або вказати конкретний пристрій
flutter devices
flutter run -d <device_id>
```

### 5. Перевірка

1. Натисніть **«Додати книгу»**
2. Заповніть форму (назва, автор, сторінки, жанр)
3. Збережіть — книга з’явиться у списку
4. Натисніть на книгу, щоб змінити статус «прочитано»
5. Використовуйте пошук за автором і фільтри
6. Видаліть книгу через меню ⋮

---

## Як зібрати APK

### Debug APK (швидко, для тестування)

```bash
flutter build apk --debug
```

Файл буде тут:
```
build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (оптимізований)

```bash
flutter build apk --release
```

Файл:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Split APK (менший розмір для кожної архітектури)

```bash
flutter build apk --split-per-abi --release
```

Отримаєте окремі файли:
- `app-armeabi-v7a-release.apk`
- `app-arm64-v8a-release.apk`
- `app-x86_64-release.apk`

### App Bundle (для Google Play)

```bash
flutter build appbundle --release
```

Файл:
```
build/app/outputs/bundle/release/app-release.aab
```

---

## Залежності

| Пакет            | Призначення                          |
|------------------|--------------------------------------|
| `sqflite`        | SQLite для Flutter                   |
| `path`           | Робота зі шляхами до БД              |
| `path_provider`  | Отримання шляху до директорії додатка|
| `intl`           | Форматування дати                    |

---

## Модель даних

```dart
class Book {
  final int? id;
  final String title;
  final String author;
  final int pages;
  final String genre;
  final bool isRead;
  final DateTime addedDate;
}
```

Таблиця `books` + індекс `idx_author` на полі `author`.
