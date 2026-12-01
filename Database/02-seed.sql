-- RecipeTin Eats sample data for the existing PostgreSQL schema.
-- Sources:
-- https://www.recipetineats.com/vodka-pasta/#recipe
-- https://www.recipetineats.com/bagels-recipe/
-- https://www.recipetineats.com/beef-rice-noodles/
--
-- Run the whole file in pgAdmin 4 Query Tool.
-- This script DOES NOT create or drop any permanent table.
-- It avoids duplicate recipes/ingredients/categories by name and
-- uses junction-table primary keys to avoid duplicate links.
-- It assumes names are unique within your existing data.
-- Instructions below are shortened paraphrases; consult the sources for full methods.

BEGIN;

CREATE TEMP TABLE _seed_recipes (
    name text PRIMARY KEY,
    category_name text NOT NULL,
    instructions text NOT NULL
) ON COMMIT DROP;

INSERT INTO _seed_recipes (name, category_name, instructions) VALUES
(
    'Penne alla Vodka',
    'Pasta',
    E'1. Boil the penne in salted water until al dente, saving some starchy water before draining. Use 2 tsp of the measured salt in the pasta water.\n'
    || E'2. Soften the diced onion and garlic in olive oil. Stir in tomato paste and cook until its colour deepens.\n'
    || E'3. Add cream, vodka, chilli flakes, pepper and the remaining 3/4 tsp salt. Simmer briefly and melt in the parmesan.\n'
    || '4. Toss with pasta and 1/2 cup of its cooking water; loosen with more water if needed. Finish with parsley.'
),
(
    'Bagels',
    'Bread',
    E'1. Mix bread flour, 375 ml warm water, yeast, sugar and salt into a dough. Rest for 20 minutes, then knead until elastic.\n'
    || E'2. Let rise until noticeably larger (about 1 to 1 1/2 hours). Divide into eight pieces and shape into rings. Rest briefly, then proof for about 30 minutes or refrigerate overnight for deeper flavour.\n'
    || E'3. Warm 2 litres of water with honey and baking soda. Gently poach each bagel for around a minute on each side.\n'
    || E'4. For sesame-topped bagels, whisk the egg white with 1/2 tsp water, brush the poached bagels and add sesame seeds. Bake around 20 minutes at 220 C (200 C fan) and cool before slicing.\n'
    || 'Water total in ingredients includes dough, poaching bath and optional egg-white wash. The original page also offers other topping choices.'
),
(
    'Beef Rice Noodles',
    'Noodles',
    E'1. Coat thin slices of steak with baking soda and rest for 20 minutes. Rinse, dry and mix with 2 tsp of the measured light soy sauce.\n'
    || E'2. Soak the rice noodles as directed on the packet and drain. Stir together the remaining 1 tbsp light soy sauce, dark soy sauce, oyster sauce, sugar, water and pepper for the sauce.\n'
    || E'3. In a hot wok, soften the onion in peanut oil; add beef and then garlic. Stir-fry the firm parts of the greens before adding the leaves.\n'
    || '4. Add the noodles and sauce, toss until everything is hot and coated, then serve at once. A quantity of 7 baby bok choy was selected from the source range of 6 to 8.'
);

-- Add categories and recipes by name (no hard-coded IDs).
INSERT INTO category (name)
SELECT DISTINCT s.category_name
FROM _seed_recipes s
WHERE NOT EXISTS (
    SELECT 1 FROM category c WHERE c.name = s.category_name
);

INSERT INTO recipe (name, category_id, instructions)
SELECT s.name, c.id, s.instructions
FROM _seed_recipes s
JOIN category c ON c.name = s.category_name
WHERE NOT EXISTS (
    SELECT 1 FROM recipe r WHERE r.name = s.name
);

-- Bagels are vegetarian with the chosen optional egg-white/sesame topping.
-- No automatic diet label is assigned to the other recipes.
INSERT INTO diet (name)
SELECT 'Vegetarian'
WHERE NOT EXISTS (SELECT 1 FROM diet WHERE name = 'Vegetarian');

INSERT INTO recipe_diet (recipe_id, diet_id)
SELECT r.id, d.id
FROM recipe r
JOIN diet d ON d.name = 'Vegetarian'
WHERE r.name = 'Bagels'
ON CONFLICT (recipe_id, diet_id) DO NOTHING;

CREATE TEMP TABLE _seed_ingredients (
    recipe_name text NOT NULL,
    ingredient_name text NOT NULL,
    quantity double precision NOT NULL,
    unit text NOT NULL,
    PRIMARY KEY (recipe_name, ingredient_name)
) ON COMMIT DROP;

-- For ingredients used at several stages, quantities are added together
-- because the existing PK allows one ingredient row per recipe.
INSERT INTO _seed_ingredients
    (recipe_name, ingredient_name, quantity, unit)
VALUES
-- PENNE ALLA VODKA (4-5 servings)
('Penne alla Vodka', 'Penne pasta',          500,    'g'),
('Penne alla Vodka', 'Kosher salt',          2.75,   'tsp'),
('Penne alla Vodka', 'Olive oil',            1.5,    'tbsp'),
('Penne alla Vodka', 'Onion',                0.5,    'pcs'),
('Penne alla Vodka', 'Garlic',               2,      'cloves'),
('Penne alla Vodka', 'Tomato paste',         140,    'g'),
('Penne alla Vodka', 'Heavy cream',          1.25,   'cup'),
('Penne alla Vodka', 'Vodka',                1.0/3,  'cup'),
('Penne alla Vodka', 'Chilli flakes',        0.5,    'tsp'),
('Penne alla Vodka', 'Black pepper',         1,      'pinch'),
('Penne alla Vodka', 'Parmesan',             50,     'g'),
('Penne alla Vodka', 'Pasta cooking water',  0.5,    'cup'),
('Penne alla Vodka', 'Parsley',              2,      'tsp'),

-- BAGELS (8 bagels, using sesame as a selected optional topping)
('Bagels', 'Bread flour',             4.25,   'cup'),
('Bagels', 'Water',                   2377.5, 'ml'),
('Bagels', 'Instant yeast',           6,      'g'),
('Bagels', 'White sugar',             25,     'g'),
('Bagels', 'Kosher salt',             15,     'g'),
('Bagels', 'Honey',                   3,      'tbsp'),
('Bagels', 'Baking soda',             10,     'g'),
('Bagels', 'Egg white',               1,      'pcs'),
('Bagels', 'White sesame seeds',      12,     'tsp'),

-- BEEF RICE NOODLES (2-3 servings)
('Beef Rice Noodles', 'Rump steak',          200,    'g'),
('Beef Rice Noodles', 'Baking soda',         0.5,    'tsp'),
('Beef Rice Noodles', 'Light soy sauce',     5,      'tsp'),
('Beef Rice Noodles', 'Peanut oil',          2,      'tbsp'),
('Beef Rice Noodles', 'Rice noodles',        200,    'g'),
('Beef Rice Noodles', 'Garlic',              3,      'cloves'),
('Beef Rice Noodles', 'Onion',               0.5,    'pcs'),
('Beef Rice Noodles', 'Baby bok choy',       7,      'pcs'),
('Beef Rice Noodles', 'Dark soy sauce',      1.5,    'tbsp'),
('Beef Rice Noodles', 'Oyster sauce',        3,      'tbsp'),
('Beef Rice Noodles', 'White sugar',         2,      'tsp'),
('Beef Rice Noodles', 'Water',               1,      'tbsp'),
('Beef Rice Noodles', 'White pepper',        1,      'pinch');

INSERT INTO ingredient (name)
SELECT DISTINCT si.ingredient_name
FROM _seed_ingredients si
WHERE NOT EXISTS (
    SELECT 1 FROM ingredient i WHERE i.name = si.ingredient_name
);

INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity, unit)
SELECT r.id, i.id, si.quantity, si.unit
FROM _seed_ingredients si
JOIN recipe r ON r.name = si.recipe_name
JOIN ingredient i ON i.name = si.ingredient_name
ON CONFLICT (recipe_id, ingredient_id) DO NOTHING;

COMMIT;

-- Confirm ingredient counts:
SELECT r.id, r.name, COUNT(ri.ingredient_id) AS ingredient_count
FROM recipe r
LEFT JOIN recipe_ingredients ri ON ri.recipe_id = r.id
WHERE r.name IN ('Penne alla Vodka', 'Bagels', 'Beef Rice Noodles')
GROUP BY r.id, r.name
ORDER BY r.name;
