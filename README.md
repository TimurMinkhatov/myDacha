# 🌱 Dacha Planner

## Скриншоты

| Посадки | Задачи | Покупки |
|---|---|---|
| ![Посадки](Screenshots/plantings.png) | ![Задачи](Screenshots/tasks.png) | ![Покупки](Screenshots/shopping.png) |

| Посадки с данными | Задачи с данными | Покупки с данными |
|---|---|---|
| ![Посадки](Screenshots/plantings_content.png) | ![Задачи](Screenshots/tasks_content.png) | ![Покупки](Screenshots/shopping_content.png) |



Мобильный помощник для дачника — ведите записи о посадках, планируйте задачи и отслеживайте список покупок.

---

## Основные функции

- **Посадки** — список культур с фильтрацией по зоне, детальный экран, добавление/редактирование, сезонные подсказки
- **Задачи** — список задач с фильтром по сезону, отметка выполнения свайпом, UIKit-таблица
- **Покупки** — список с чекбоксами, поиск по названию и магазину, подсчёт итоговой суммы

---

## Архитектура

**MVVM + Observation**

```
View → ViewModel → Storage / Service
```

- `@Observable` ViewModel — состояние и бизнес-логика
- View — только отображение, никакой логики
- `TipsService` — сетевой слой (загрузка сезонных подсказок)
- `PlantingsStorage` / `TasksStorage` / `ShoppingStorage` — локальное хранение за протоколами
- Зависимости передаются через `init` и `.environment()`

---

## Используемые технологии

| Технология | Применение |
|---|---|
| SwiftUI | весь UI |
| SwiftData | локальное хранение всех сущностей |
| URLSession + async/await | загрузка сезонных подсказок из bundle (file://) |
| UITableViewController (UIKit) | список задач на экране задач |
| UIViewControllerRepresentable | интеграция UIKit в SwiftUI |
| TabView + NavigationStack | навигация |
| @Observable | ViewModel |
| Lottie (SPM) | анимации empty state |
| XCTest | тестирование |

---

## Как запустить проект

1. Откройте `myDacha.xcodeproj` в Xcode 16+
2. Добавьте Lottie через SPM: `File → Add Package Dependencies`
   - URL: `https://github.com/airbnb/lottie-ios`
3. Добавьте три Lottie-файла в `Resources/`:
   - `garden_empty.json` — для empty state посадок
   - `tasks_empty.json` — для empty state задач
   - `shopping.json` — для empty state покупок
   - Скачать бесплатные анимации можно на [lottiefiles.com](https://lottiefiles.com)
4. Выберите симулятор iPhone и нажмите Run (⌘R)

---

## Как запустить тесты

```
⌘U — запустить все тесты
```

Или через меню: `Product → Test`

Тесты покрывают:
- PlantingsViewModel — загрузка, empty state, ошибка, добавление, удаление, обновление, фильтрация по зоне
- TasksViewModel — загрузка, empty state, ошибка, добавление, удаление, обновление, toggle, фильтр по сезону, сортировка по дате
- ShoppingViewModel — загрузка, empty state, ошибка, добавление, удаление, toggle, подсчёт суммы, поиск, persistence
- TipsService — mock и реальная реализация, bundle JSON, все 12 месяцев

---

## LLM-инструменты

**Claude (claude.ai/code)** — использовался для:
- Проектирования архитектуры (MVVM + Observation, слои Storage/Service)
- Написания всего кода проекта
- Написания тестов с mock-объектами
- UIKit-интеграции (`UITableViewController` через `UIViewControllerRepresentable`)

---

## Структура проекта

```
myDacha/
├── App/
│   ├── DachaApp.swift         # @main, ModelContainer
│   └── RootView.swift         # TabView + DI
├── Models/
│   ├── Planting.swift
│   ├── DachaTask.swift
│   ├── ShoppingItem.swift
│   ├── SeasonTip.swift
│   └── ViewState.swift
├── Services/
│   ├── TipsService.swift      # protocol + NetworkError
│   ├── TipsServiceImpl.swift  # URLSession + bundle JSON
│   └── MockTipsService.swift
├── Storage/
│   ├── PlantingsStorage.swift (+ Impl)
│   ├── TasksStorage.swift (+ Impl)
│   └── ShoppingStorage.swift (+ Impl)
├── ViewModels/
│   ├── PlantingsViewModel.swift
│   ├── TasksViewModel.swift
│   └── ShoppingViewModel.swift
├── Views/
│   ├── Plantings/
│   ├── Tasks/
│   ├── Shopping/
│   └── Components/
└── Resources/
    ├── tips.json
    ├── garden_empty.json
    ├── tasks_empty.json
    └── shopping.json
```
