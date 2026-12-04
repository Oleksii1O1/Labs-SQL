# Лабораторна робота №4: Backend REST API на Flask + MySQL

## Опис проекту
Даний проект є реалізацією RESTful API для бази даних агентства дитячих свят та аніматорів (`animators_db`) відповідно до вимог лабораторної роботи №4.

## Архітектура проекту
Проект спроектовано за принципами багатошарової архітектури (Separation of Concerns):
- **Domain (`my_project/auth/domain`)**: ORM-моделі таблиць бази даних SQLAlchemy з методами серіалізації/десеріалізації (`put_into_dto` та `create_from_dto`).
- **DAO (`my_project/auth/dao`)**: Data Access Objects із базовим класом `GeneralDAO` для виконання операцій з БД.
- **Service (`my_project/auth/service`)**: шар бізнес-логіки з базовим класом `GeneralService`.
- **Controller (`my_project/auth/controller`)**: обробка бізнес-логіки та формування DTO-відповідей із базовим класом `GeneralController`.
- **Route (`my_project/auth/route`)**: модульні Flask Blueprints, що відображають HTTP-маршрути до контролерів.
- **Config (`config/app.yml`)**: конфігурація підключення до MySQL та параметрів сервера.
- **Tests (`tests/`)**: автоматизовані тести на `pytest` та колекція запитів для **Postman** (`postman_collection.json`).

---

## Структура каталогу
```text
app/
├── config/
│   └── app.yml                     # Налаштування БД MySQL та сервера
├── my_project/
│   ├── auth/
│   │   ├── controller/             # Web-контролери
│   │   ├── dao/                    # DAO-класи (робота з БД)
│   │   ├── domain/                 # ORM-моделі та зв'язки
│   │   ├── route/                  # Flask маршрути (Blueprints)
│   │   └── service/                # Сервіси (бізнес-логіка)
│   ├── ui/
│   ├── utils/
│   └── __init__.py                 # Application Factory (create_app)
├── tests/
│   ├── postman_collection.json     # Колекція запитів для Postman
│   ├── test_api.py                 # Pytest тести
│   └── __init__.py
├── .gitignore
├── app.py                          # Головна точка входу для запуску
├── data.sql                        # SQL-дамп структури та даних БД
├── requirements.txt                # Залежності проекту
└── setup.py                        # Пакетний дескриптор
```

---

## Встановлення та запуск

### 1. Встановлення залежностей
```bash
pip install -r requirements.txt
```

### 2. Налаштування бази даних
Імпортуйте структуру та тестові дані у вашу СУБД MySQL:
```bash
mysql -u root -p < data.sql
```
Відредагуйте параметри доступу до MySQL у файлі `config/app.yml` (користувач, пароль, порт). За замовчуванням у разі недоступності локального MySQL сервер автоматично активує SQLite fallback для локального тестування.

### 3. Запуск веб-сервера
```bash
python app.py
```
Сервер буде доступний за адресою: `http://127.0.0.1:5000`.

---

## Запуск автоматизованих тестів
```bash
pytest tests/test_api.py -v
```

---

## Тестування в Postman
Файл колекції знаходиться у папці: `tests/postman_collection.json`.
Імпортуйте його в Postman (**File -> Import**). Колекція містить:
1. **CRUD Operations**: повний цикл для кожної сутності (GET, POST, PUT, DELETE).
2. **Зв'язки M:1 (зі сторони '1' до 'M')**:
   - `GET /api/agencies/1/orders` — вивід усіх замовлень для даної агенції;
   - `GET /api/clients/1/orders` — вивід усіх замовлень конкретного клієнта;
   - `GET /api/orders/1/payments` — вивід усіх оплат для даного замовлення;
   - `GET /api/addresses/1/orders` — вивід замовлень за адресою;
   - `GET /api/holiday-types/1/orders` — вивід замовлень за типом свята.
3. **Зв'язки M:M (зі стикувальних таблиць)**:
   - `GET /api/agencies/1/animators` — вивід аніматорів агенції (`agency_animators`);
   - `GET /api/animators/1/agencies` — вивід агенцій для аніматора (`agency_animators`);
   - `GET /api/animators/1/specializations` — вивід спеціалізацій аніматора (`animator_specializations`);
   - `GET /api/specializations/1/animators` — вивід аніматорів зі спеціалізацією (`animator_specializations`);
   - `GET /api/orders/1/animators` — вивід закріплених аніматорів за замовленням з ролями та гонораром (`order_animators`).
