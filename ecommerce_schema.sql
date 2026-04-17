-- SQLite database schema for the e-commerce backend
-- Run `python manage.py migrate` to create these tables automatically.

CREATE TABLE "products_product" (
    "id" integer NOT NULL PRIMARY KEY AUTOINCREMENT,
    "name" varchar(200) NOT NULL,
    "description" text NOT NULL,
    "price" real NOT NULL,
    "category" varchar(100) NOT NULL,
    "image" varchar(100) NOT NULL,
    "slug" varchar(50) UNIQUE
);

CREATE TABLE "categories_category" (
    "id" integer NOT NULL PRIMARY KEY AUTOINCREMENT,
    "name" varchar(100) NOT NULL
);

CREATE TABLE "accounts_wishlist" (
    "id" integer NOT NULL PRIMARY KEY AUTOINCREMENT,
    "product_id" bigint NOT NULL REFERENCES "products_product" ("id") DEFERRABLE INITIALLY DEFERRED,
    "user_id" integer NOT NULL REFERENCES "auth_user" ("id") DEFERRABLE INITIALLY DEFERRED
);

CREATE INDEX "accounts_wishlist_product_id_40d7fd21" ON "accounts_wishlist" ("product_id");
CREATE INDEX "accounts_wishlist_user_id_9f03cf05" ON "accounts_wishlist" ("user_id");

CREATE TABLE "accounts_cart" (
    "id" integer NOT NULL PRIMARY KEY AUTOINCREMENT,
    "quantity" integer NOT NULL,
    "product_id" bigint NOT NULL REFERENCES "products_product" ("id") DEFERRABLE INITIALLY DEFERRED,
    "user_id" integer NOT NULL REFERENCES "auth_user" ("id") DEFERRABLE INITIALLY DEFERRED
);

CREATE UNIQUE INDEX "accounts_cart_user_id_product_id_61a0fc2d_uniq" ON "accounts_cart" ("user_id", "product_id");
CREATE INDEX "accounts_cart_product_id_53e5d9f5" ON "accounts_cart" ("product_id");
CREATE INDEX "accounts_cart_user_id_18c76270" ON "accounts_cart" ("user_id");

-- Note: Django also creates the auth tables like auth_user, auth_group, and auth_permission
-- when the built-in auth application is enabled.
