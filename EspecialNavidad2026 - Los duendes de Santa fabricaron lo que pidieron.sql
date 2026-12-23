
SELECT * 
FROM mundodedatos.navidad.cartas_santa;


SELECT * 
FROM mundodedatos.navidad.regalos_duendes; 


CREATE OR REPLACE TABLE navidad.auditoria_base AS 
SELECT c.id_carta,
       c.nombre,
       c.carta,
       r.duende,
       r.url_regalo,
       OBJ.FETCH_METADATA(
        OBJ.MAKE_REF(
          r.url_regalo,
          'mundodedatos.us.santa-regalos'
        )
       ) imagen_ref 
FROM mundodedatos.navidad.cartas_santa c JOIN 
     mundodedatos.navidad.regalos_duendes r ON c.id_carta = r.id_carta; 

SELECT * 
FROM navidad.auditoria_base;      


CREATE OR REPLACE TABLE navidad.resultados_similitud AS 
SELECT  id_carta,
        nombre,
        duende,
        carta,
        url_regalo,
        AI.SIMILARITY (
          carta,
          imagen_ref,
          endpoint => 'gemini-embedding-2',
          connection_id => 'mundodedatos.us.santa-regalos'
        ) similitud 
FROM navidad.auditoria_base; 

CREATE OR REPLACE TABLE navidad.resultados_descripcion AS 
SELECT id_carta,
       nombre,
       duende,
       carta,
       url_regalo,
       AI.GENERATE(
        STRUCT(
          'Describe objetivamente el juguete que aparece en la imagen. Identifica el tipo de juguete, color, accesorios y personaje, si es reconocible. No inventes características que no puedan observarse. Genera una descripción breve en un solo párrafo, con un máximo de 40 palabras. No utilices encabezados, listas ni formato markdown. Devuelve únicamente la descripción del juguete. Responde en español.',
          imagen_ref
        ),
        endpoint => 'gemini-3.1-flash-lite',
        connection_id => 'mundodedatos.us.santa-regalos'
       ).result descripcion_regalo       
FROM navidad.auditoria_base;


SELECT * 
FROM navidad.resultados_descripcion;


SELECT  id_carta,
        nombre,
        duende,
        carta,
        descripcion_regalo,
        AI.SIMILARITY(
          carta,
          descripcion_regalo,
          endpoint => 'gemini-embedding-2',
          connection_id => 'mundodedatos.us.santa-regalos'
        ) similitud_textual 
FROM navidad.resultados_descripcion;


CREATE TABLE navidad.resultados_auditoria AS 
SELECT id_carta,
        nombre,
        duende,
        carta,
        descripcion_regalo,
        AI.GENERATE(
          CONCAT(
            '''
              Actúa como auditor de calidad de la fábrica de juguetes de Santa Claus.
              Compara la solicitud del niño con la descripción del regalo fabricado.
              Evalúa el cumplimiento de la solicitud. No supongas caracteristicas que no estén presentes en la descripción.
              Emite un dictamen y una justificación breve en español.
              Los dictámenes permitidos son: COMPLETO, PARCIAL, INCORRECTO y NO VERIFICABLE.
              Aplica estrictamente los siguientes criterios:

              COMPLETO: El regalo cumple con todas las caracteristicas solicitadas.
              PARCIAL: El regalo corresponde al producto o pesonaje solicitado, pero incumple algún atributo secundario, como color o accesorios. 
              INCORRECTO: El regalo corresponde a un producto o personake diferente del solicitado.
              NO VERIFICABLE: La descipcion no proporciona evidencia suficiente para determinar el cumplimiento.

              No confundas similitud semántica con cumplimiento de los requisitos.
            ''',
            '\nSolicitud: ', carta,
            '\nRegalo:', descripcion_regalo
          ),
          endpoint => 'gemini-3.1-flash-lite',
          connection_id => 'mundodedatos.us.santa-regalos',

          output_schema => '''
                            dictamen      STRING,
                            justificaion  STRING,
                            recomendacion STRING
                           '''
        ) audotoria        
FROM navidad.resultados_descripcion;


SELECT * 
FROM navidad.resultados_auditoria;
