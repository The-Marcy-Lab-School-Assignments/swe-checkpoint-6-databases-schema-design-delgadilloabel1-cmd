-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;


-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE chefs (
  chef_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  hometown TEXT,
  specialty_cuisine TEXT
);

CREATE TABLE recipes (
  recipe_id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  cook_time_minutes INTEGER,
  chef_id INTEGER REFERENCES chefs(chef_id)
);

CREATE TABLE ingredients (
  ingredient_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  unit TEXT NOT NULL
);

CREATE TABLE recipe_ingredients (
  recipe_ingredient_id SERIAL PRIMARY KEY,
  recipe_id INTEGER REFERENCES recipes(recipe_id),
  ingredient_id INTEGER REFERENCES ingredients(ingredient_id),
  quantity NUMERIC NOT NULL,
  UNIQUE (recipe_id, ingredient_id)
);


-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
-- Chefs
INSERT INTO chefs (name, hometown, specialty_cuisine) VALUES
('Abel Delgadillo', 'Mexico City, Mexico', 'Mexican'),
('John Doe', 'Seoul, South Korea', 'Korean'),
('Amanda Navarro', 'Munich, Germany', 'German'),
('Marcus Samuelsson', 'Stockholm, Sweden', 'African');

-- Recipes
INSERT INTO recipes (title, description, cook_time_minutes, chef_id) VALUES
('Garlic Pasta', 'Simple garlic pasta', 20, 1),
('Fried Rice', 'Classic fried rice', 25, 2),
('Tomato Soup', 'Warm tomato soup', 30, 3),
('Jollof Rice', 'West African rice dish', 40, 4);

-- Ingredients
INSERT INTO ingredients (name, unit) VALUES
('pasta', 'ounces'),
('garlic', 'cloves'),
('olive oil', 'tablespoons'),
('rice', 'cups'),
('eggs', 'whole'),
('soy sauce', 'tablespoons'),
('tomatoes', 'whole'),
('onion', 'whole'),
('chicken broth', 'cups');

-- Recipe Ingredients (association table)
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
-- Garlic Pasta
(1, 1, 8),
(1, 2, 4),
(1, 3, 3),

-- Fried Rice
(2, 4, 2),
(2, 5, 2),
(2, 6, 2),

-- Tomato Soup
(3, 7, 4),
(3, 8, 1),
(3, 9, 2),

-- Jollof Rice (reuse ingredients for realism)
(4, 4, 3),
(4, 7, 5),
(4, 8, 1);


-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT r.title, r.cook_time_minutes
FROM recipes r
JOIN chefs c ON r.chef_id = c.chef_id
WHERE c.name = 'Marcus Samuelsson';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT i.name, i.unit, ri.quantity
FROM recipes r
JOIN recipe_ingredients ri ON r.recipe_id = ri.recipe_id
JOIN ingredients i ON ri.ingredient_id = i.ingredient_id
WHERE r.title = 'Jollof Rice';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT c.name, COUNT(r.recipe_id) AS recipe_count
FROM chefs c
LEFT JOIN recipes r ON c.chef_id = r.chef_id
GROUP BY c.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT i.name, COUNT(ri.recipe_id) AS recipe_count
FROM ingredients i
JOIN recipe_ingredients ri ON i.ingredient_id = ri.ingredient_id
GROUP BY i.name
HAVING COUNT(ri.recipe_id) > 3;