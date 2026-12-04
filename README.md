# База даних сервісу замовлення аніматорів (`animators_db`)

Репозиторій містить SQL-сценарій для розгортання та наповнення реляційної бази даних **«Агенції та замовлення аніматорів»** у СУБД **MySQL**, виконаний у межах **Лабораторної роботи №3**.



## Відповідність вимогам методички

Сценарій у [`lab3_animators_db.sql`](./lab3_animators_db.sql) реалізує всі вимоги завдання:

1. **Третя нормальна форма (3НФ) та первинні ключі (PK):**
   - Кожна таблиця має первинний ключ: сурогатні ключі з `AUTO_INCREMENT` для основних сутностей і довідників, а також складені первинні ключі для зв'язуючих таблиць (`agency_animators`, `animator_specializations`, `order_animators`).
   - Повторювані та довідкові значення винесено в окремі таблиці (`holiday_types`, `order_statuses`, `roles`, `payment_methods`, `specializations`, `addresses`), що усуває надлишковість і транзитивні залежності.
2. **Повторний запуск без помилок (ідемпотентність):**
   - Передбачено `DROP DATABASE IF EXISTS animators_db;`, `CREATE DATABASE IF NOT EXISTS animators_db ...` (з кодуванням `utf8mb4` / `utf8mb4_unicode_ci`) та `DROP TABLE IF EXISTS ...` у зворотному порядку зовнішніх ключів (спочатку залежні таблиці, потім батьківські).
3. **Коректний порядок заповнення даними:**
   - Спочатку заповнюються незалежні таблиці та довідники (`addresses`, `agencies`, `animators`, `specializations`, `clients`, `holiday_types`, `order_statuses`, `roles`, `payment_methods`), далі — зв'язки M:N (`agency_animators`, `animator_specializations`), замовлення (`orders`), призначення аніматорів (`order_animators`) та платежі (`payments`).
   - Основні та зв'язуючі таблиці містять по 10–15 записів (довідники `order_statuses` і `payment_methods` містять по 6 записів відповідно до переліку статусів і способів оплати).
4. **Додаткові індекси (понад 2):**
   - Створено низку додаткових індексів (`INDEX` та `UNIQUE INDEX`) для прискорення пошуку, фільтрації та сортування (детальніше нижче).

---

## Схема бази даних

База даних складається з **14 таблиць**:

### Основні сутності та довідники
| Таблиця | Опис | Первинний ключ | К-сть записів |
| :--- | :--- | :--- | :---: |
| `addresses` | Адреси та назви локацій проведення заходів | `address_id` | 12 |
| `agencies` | Агенції з організації свят | `agency_id` | 10 |
| `animators` | Аніматори та їхня погодинна ставка (`hourly_rate`) | `animator_id` | 12 |
| `specializations` | Спеціалізації аніматорів (клоунада, аквагрим тощо) | `specialization_id` | 10 |
| `clients` | Клієнти (замовники) | `client_id` | 12 |
| `holiday_types` | Типи свят (день народження, випускний тощо) | `holiday_type_id` | 10 |
| `order_statuses` | Статуси замовлень | `status_id` | 6 |
| `roles` | Ролі аніматорів у конкретному замовленні | `role_id` | 10 |
| `payment_methods` | Способи оплати | `method_id` | 6 |

### Транзакційні та зв'язуючі таблиці
| Таблиця | Опис | Первинний ключ | К-сть записів |
| :--- | :--- | :--- | :---: |
| `agency_animators` | Співпраця аніматорів з агенціями (`cooperation_start`) | `(agency_id, animator_id)` | 14 |
| `animator_specializations` | Спеціалізації кожного аніматора | `(animator_id, specialization_id)` | 14 |
| `orders` | Замовлення (агенція, клієнт, адреса, дата, тривалість, сума) | `order_id` | 12 |
| `order_animators` | Призначені на замовлення аніматори, їхні ролі та гонорар (`fee`) | `(order_id, animator_id)` | 15 |
| `payments` | Платежі за замовленнями (`amount`, `paid_at`) | `payment_id` | 12 |

### ER-діаграма зв'язків

```mermaid
erDiagram
    agencies ||--o{ agency_animators : "співпрацює"
    animators ||--o{ agency_animators : "працює з"
    animators ||--o{ animator_specializations : "має"
    specializations ||--o{ animator_specializations : "належить"

    agencies ||--o{ orders : "приймає"
    clients ||--o{ orders : "створює"
    holiday_types ||--o{ orders : "визначає тип"
    addresses ||--o{ orders : "місце проведення"
    order_statuses ||--o{ orders : "має статус"

    orders ||--o{ order_animators : "включає"
    animators ||--o{ order_animators : "виконує"
    roles ||--o{ order_animators : "у ролі"

    orders ||--o{ payments : "оплачується"
    payment_methods ||--o{ payments : "спосіб"
```

---

## Індекси для оптимізації запитів

Окрім індексів під первинні (`PRIMARY KEY`) та зовнішні ключі (`FOREIGN KEY`), у скрипті додано:

- **Пошук та фільтрація за локацією й датами:**
  - `idx_addresses_city` на `addresses(city)`
  - `idx_agencies_city` на `agencies(city)`
  - `idx_orders_agency_date` на `orders(agency_id, event_date)` — складений індекс для розкладу агенції за датами
  - `idx_orders_event_date` на `orders(event_date)`
  - `idx_payments_paid_at` на `payments(paid_at)`
- **Пошук персоналу та клієнтів:**
  - `idx_animators_name` на `animators(last_name, first_name)`
  - `idx_animators_rate` на `animators(hourly_rate)`
  - `idx_clients_full_name` на `clients(full_name)`
- **Унікальні обмеження (`UNIQUE INDEX`):**
  - Назви довідників та агенцій (`uq_agencies_name`, `uq_specializations_name`, `uq_holiday_types_name`, `uq_order_statuses_name`, `uq_roles_name`, `uq_payment_methods_name`)
  - Контактні телефони (`uq_agencies_phone`, `uq_animators_phone`, `uq_clients_phone`)

---

## Як запустити

### Через MySQL CLI
```bash
mysql -u root -p < lab3_animators_db.sql
```

### Через MySQL Workbench
1. Відкрийте файл [`lab3_animators_db.sql`](./lab3_animators_db.sql) у MySQL Workbench (`File -> Open SQL Script...`).
2. Виконайте весь скрипт (`Ctrl+Shift+Enter`).
3. Скрипт можна безпечно запускати повторно — перед створенням він очищує попередні об'єкти бази даних `animators_db`.
