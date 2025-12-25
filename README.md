# 🇵🇰 Pakistan Economic Analytics Dashboard

A comprehensive Django-MySQL web application for analyzing Pakistani economic data from 1970 to 2025.

> **Important:** This project uses **pure MySQL** without Django ORM. All database operations are performed using stored procedures, views, functions, and triggers.

## 📊 Features

### Database Features (Pure MySQL - No ORM)
- ✅ **Normalized Tables** - 20+ properly normalized tables
- ✅ **Stored Procedures** - 30+ procedures for all CRUD operations
- ✅ **MySQL Views** - 15+ views for complex queries
- ✅ **MySQL Functions** - 12+ utility functions
- ✅ **Triggers** - Audit logging and data validation

### User Roles & Permissions
| Role | View | Edit | Delete | Approve |
|------|------|------|--------|---------|
| Admin | ✅ | ✅ | ✅ | ✅ |
| Data Editor | ✅ | ✅ (needs approval) | ❌ | ❌ |
| Viewer | ✅ | ❌ | ❌ | ❌ |

### Application Features
- 📈 Interactive charts with Chart.js
- 🔍 Advanced filtering (via stored procedures)
- 📥 Data export (CSV/JSON)
- 📝 Audit logging for all changes
- ✅ Approval workflow for data changes
- 📱 Responsive Bootstrap 5 UI
- 🔒 Session-based authentication

## 🏗️ Project Structure

```
pakistan_economics/
├── pakistan_economics/          # Django project settings
│   ├── settings.py
│   ├── urls.py
│   └── wsgi.py
├── analytics/                   # Main application
│   ├── db_helper.py            # Repository pattern for MySQL
│   ├── views.py                # Django views (raw SQL)
│   ├── middleware.py           # Auth middleware
│   ├── context_processors.py
│   └── urls.py
├── templates/                   # HTML templates
│   ├── base.html
│   ├── auth/
│   ├── dashboard/
│   ├── sectors/
│   ├── indicators/
│   ├── data/
│   ├── approvals/
│   ├── users/
│   └── reports/
├── static/                      # CSS/JS files
│   ├── css/style.css
│   └── js/main.js
├── database/                    # MySQL scripts
│   ├── 01_schema.sql           # Table definitions
│   ├── 02_procedures.sql       # Stored procedures
│   ├── 03_views_functions.sql  # Views and functions
│   ├── 04_triggers.sql         # Triggers
│   └── 05_sample_data.sql      # Sample data
├── manage.py
├── requirements.txt
└── README.md
```

## 🚀 Installation

### Prerequisites
- Python 3.10+
- MySQL 8.0+
- pip (Python package manager)

### Step 1: Create MySQL Database

```sql
CREATE DATABASE pe_database CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'pe_user'@'localhost' IDENTIFIED BY 'your_password';
GRANT ALL PRIVILEGES ON pe_database.* TO 'pe_user'@'localhost';
FLUSH PRIVILEGES;
```

### Step 2: Run Database Scripts

Execute the SQL scripts in order:

```bash
mysql -u pe_user -p pe_database < database/01_schema.sql
mysql -u pe_user -p pe_database < database/02_procedures.sql
mysql -u pe_user -p pe_database < database/03_views_functions.sql
mysql -u pe_user -p pe_database < database/04_triggers.sql
mysql -u pe_user -p pe_database < database/05_sample_data.sql
```

### Step 3: Install Python Dependencies

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### Step 4: Configure Settings

Update `pakistan_economics/settings.py` with your database credentials:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': 'pe_database',
        'USER': 'pe_user',
        'PASSWORD': 'your_password',
        'HOST': 'localhost',
        'PORT': '3306',
    }
}
```

### Step 5: Run the Server

```bash
python manage.py runserver
```

Visit: http://127.0.0.1:8000

## 🔐 Default Login Credentials

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Admin |
| editor1 | editor123 | Data Editor |
| viewer1 | viewer123 | Viewer |

## 📦 Database Concepts Used

### Stored Procedures

```sql
-- Example: Get economic data with filters
CALL sp_get_economic_data(
    p_sector_id,
    p_indicator_id,
    p_start_year,
    p_end_year,
    p_limit,
    p_offset
);
```

### Views

```sql
-- Example: Dashboard statistics view
SELECT * FROM v_dashboard_stats;
```

### Functions

```sql
-- Example: Calculate growth rate
SELECT fn_calculate_growth_rate(100, 90) AS growth_rate;
-- Returns: 11.11%
```

### Triggers

```sql
-- Triggers automatically:
-- - Log all INSERT/UPDATE/DELETE operations
-- - Calculate growth rates on data insert
-- - Validate data before operations
```

## 📊 Economic Sectors Covered

1. **Real Sector** - GDP, Growth, Production
2. **Fiscal Sector** - Revenue, Expenditure, Budget
3. **Monetary Sector** - Money Supply, Credit, Inflation
4. **External Sector** - Trade, BoP, Forex
5. **Debt Sector** - Public & External Debt
6. **Agriculture** - Crop Production
7. **Social Sector** - Population, Education, Health

## 📈 Data Sources

- Pakistan Bureau of Statistics (PBS)
- State Bank of Pakistan (SBP)
- Ministry of Finance (MoF)
- Federal Board of Revenue (FBR)
- Pakistan Economic Survey

## 🛠️ API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/sectors/` | GET | List all sectors |
| `/api/indicators/` | GET | List indicators |
| `/api/data/` | GET | Get economic data |
| `/api/chart-data/` | GET | Get chart-ready data |
| `/api/dashboard-stats/` | GET | Dashboard statistics |

## 📝 Approval Workflow

1. **Data Editor** proposes a change
2. Change request is stored with status "Pending"
3. **Admin** reviews the request
4. Admin can **Approve** or **Reject**
5. If approved, data is updated automatically
6. All actions are logged in audit trail

## 🔧 Key Files

### db_helper.py
Repository pattern implementation for raw SQL:

```python
from analytics.db_helper import EconomicDataRepository

repo = EconomicDataRepository()
data = repo.get_data(sector_id=1, start_year=2020, end_year=2025)
```

### views.py
All views use raw SQL through stored procedures:

```python
class DashboardView(View):
    def get(self, request):
        # Uses: CALL sp_get_dashboard_data()
        stats = DashboardRepository().get_stats()
        return render(request, 'dashboard/index.html', {'stats': stats})
```

## 📱 Screenshots

[Add screenshots of the application here]

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is for educational purposes.

## 🙏 Acknowledgments

- Ministry of Finance, Government of Pakistan
- Pakistan Bureau of Statistics
- State Bank of Pakistan

---

**Developed for DBMS Course Project**

*Using pure MySQL concepts: Stored Procedures, Views, Functions, Triggers, and Normalized Tables*
