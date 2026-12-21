
DECLARE categorias_detectadas ARRAY<STRING>;

-- 1. Generamos el arreglo de categorias a partir de una muestra 
SET categorias_detectadas = (
  SELECT 
          -- Generar de 4 a 6 categorias considerando los valores de 150 reseñas tomadas de manera aleatoria
          AI.GENERATE(
            CONCAT('Analiza estas reseñas de parques de Disney y devuelve únicamente entre 4 y 6 categorías generales, cortas y mutuamente excluyentes en español para clasificarlas. No agregues descripciones, explicaciones ni numeración, solo el nombre de cada categoría',STRING_AGG(Review_Text,'\n---\n')),
            output_schema => 'categorias ARRAY<STRING>'
          ).categorias
  FROM (
    -- Tomamos muestra de 150 elementos 
    SELECT  Review_Text  
    FROM `mundodedatosmex.disney.reviews` 
    WHERE Review_Text IS NOT NULL 
    ORDER BY RAND() 
    LIMIT 150 
  )
);

-- Verificar que categorias se generaron 
SELECT categorias_detectadas; 

-- 2. Clasificar las reseñas utilizando las categorias generadas en el paso 1. AI.GENERATE 
SELECT *,
       AI.CLASSIFY(
        Review_Text,
        categories => categorias_detectadas
       ) AS categoria_asignada 
FROM `mundodedatosmex.disney.reviews` 
LIMIT 20;