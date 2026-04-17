# Backend Review and Fixes

## Summary
- Reviewed the Django backend in `e-commerce-backend`
- Added environment support and `.env.example`
- Created `requirements.txt` for package installation
- Generated SQL schema for ecommerce tables in `ecommerce_schema.sql`
- Fixed backend issues and improved request validation

## What was changed
- `backend/settings.py`
  - Added environment-based configuration for `SECRET_KEY`, `DEBUG`, `ALLOWED_HOSTS`, and database settings
  - Added support for SQLite by default and optional external DB engines via env vars
  - Moved `corsheaders.middleware.CorsMiddleware` before `CommonMiddleware` as required by `django-cors-headers`
- `backend/urls.py`
  - Removed duplicate `accounts.urls` include
- `accounts/views.py`
  - Added missing import for `AllowAny`
  - Added validation for missing `username`/`password` during signup
  - Added validation for missing `product_id` on wishlist/cart actions
  - Used `get_object_or_404` for safer product lookup
- `products/models.py`
  - Updated `slug` field to `blank=True, null=True, unique=True` to avoid duplicate-empty-string errors
- `products/migrations/0003_alter_product_slug.py`
  - Added migration for the slug field fix

## Backend structure and how it works
- `backend/settings.py` contains Django configuration, installed apps, REST framework and CORS settings.
- `backend/urls.py` exposes:
  - `api/products/` -> list products (`products.views.get_products`)
  - `api/signup/` -> user signup (`accounts.views.signup`)
  - `api/login/` -> JWT token login (`rest_framework_simplejwt`)
  - `api/wishlist/` -> authenticated wishlist GET/POST toggle
  - `api/cart/` -> authenticated cart GET/POST/DELETE
  - `api/categories/` -> list categories (`categories.views.get_categories`)
- Data models:
  - `products.Product`: name, slug, description, price, category, image
  - `categories.Category`: category name
  - `accounts.Wishlist`: user-product wishlist entries
  - `accounts.Cart`: user-product cart entries with unique `(user, product)` constraint

## Database setup
1. Create a `.env` file in `e-commerce-backend/` by copying `.env.example`
2. Install packages:
   ```bash
   pip install -r requirements.txt
   ```
3. Create the database and tables:
   ```bash
   python manage.py migrate
   ```
4. (Optional) Create a superuser:
   ```bash
   python manage.py createsuperuser
   ```

## SQL schema file
- `ecommerce_schema.sql` contains the SQL DDL for the product, category, wishlist, and cart tables.
- The built-in Django auth tables like `auth_user` are created automatically by Django's auth app.

## Notes and recommendations
- The current product model stores category as a string. A stronger relational design would use a `ForeignKey` to `Category`.
- The backend uses JWT authentication for protected endpoints. The frontend must send the `Authorization: Bearer <token>` header for `wishlist` and `cart`.
- Keep `.env` private. The repository already ignores `.env` and `db.sqlite3`.

## Bug Fixes

### Migration conflict in `products` app — duplicate `0003_` prefix

**Problem:**
Two migration files existed with the same `0003_` number in `products/migrations/`:

| File | Type | Dependency |
|---|---|---|
| `0003_alter_product_slug.py` | Schema migration (slug field fix) | `0002_product_slug` |
| `0003_load_initial_products.py` | Data migration (seed products) | `0002_product_slug` |

Both shared the same prefix **and** the same parent dependency. Django's migration resolver could not determine a linear order, causing the migrate command to fail with an ambiguous leaf node error.

**Fix:**
- Deleted the conflicting `0003_load_initial_products.py`
- Created `0004_load_initial_products.py` with updated dependencies:
  - `('products', '0003_alter_product_slug')` — ensures schema changes apply before data load
  - `('categories', '0002_load_initial_categories')` — ensures categories exist before products
- Added automatic `slug` generation inside the migration using `slugify()` since the slug field is `unique=True`

**Files changed:**

| Action | File |
|---|---|
| Deleted | `products/migrations/0003_load_initial_products.py` |
| Created | `products/migrations/0004_load_initial_products.py` |

**Result:** `python manage.py migrate` now runs cleanly and seeds all 50 categories and 50 products successfully.

---

## Seed data added
- Added 50 categories in `categories/fixtures/categories.json`
- Added 50 product entries in `products/fixtures/products.json`, each mapped to a category
- Added data migrations:
  - `categories/migrations/0002_load_initial_categories.py`
  - `products/migrations/0004_load_initial_products.py`
- After `python manage.py migrate`, the database will be populated with the seeded categories and products.
- **Note:** `0004_load_initial_products.py` depends on `0003_alter_product_slug` (slug schema fix) and `categories.0002_load_initial_categories` to ensure the right order.

## Running the Backend

Make sure you are inside the `e-commerce-backend/` directory, then run:

```bash
python manage.py runserver
```

The API will be available at:

| Endpoint | Description |
|---|---|
| `http://127.0.0.1:8000/api/products/` | List all products |
| `http://127.0.0.1:8000/api/categories/` | List all categories |
| `http://127.0.0.1:8000/api/signup/` | Register a new user |
| `http://127.0.0.1:8000/api/login/` | Obtain JWT tokens |
| `http://127.0.0.1:8000/api/wishlist/` | Wishlist (auth required) |
| `http://127.0.0.1:8000/api/cart/` | Cart (auth required) |
| `http://127.0.0.1:8000/admin/` | Django admin panel |

### Full setup from scratch

```bash
# 1. Install dependencies
pip install -r requirements.txt

# 2. Apply migrations and seed data
python manage.py migrate

# 3. (Optional) Create an admin superuser
python manage.py createsuperuser

# 4. Start the development server
python manage.py runserver
```
