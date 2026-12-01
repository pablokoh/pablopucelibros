# PUCE librería — cómo ejecutarlo en otra PC

## Requisitos
- **Java 21** (JDK, por ejemplo Eclipse Temurin 21).
- **PostgreSQL** (probado con la versión 18) con el usuario `postgres` y la misma contraseña que en `src/main/resources/application.properties`.
- Internet en el navegador (los estilos Tailwind/Flowbite se cargan desde CDN).

## Opción rápida (recomendada)
1. Descomprime el zip.
2. Doble clic en **`ejecutar.bat`**. El script:
   - busca Java y PostgreSQL,
   - si la base `libreria` no existe, la crea y carga `database/libreria.sql`,
   - arranca la aplicación (`app/libreria.jar`).
3. Cuando en la consola aparezca `Started LibreriaApplication`, abre **http://localhost:8080/libros**
   - Lista de libros (buscar por título y botón **Actualizar**): http://localhost:8080/libros
   - Registrar un libro: http://localhost:8080/libros/nuevo
   - Página de inicio: http://localhost:8080/
4. Para detenerla: `Ctrl + C` en la consola.

> Si en esa PC ya habías usado una versión anterior del zip, borra antes su base `libreria` (la columna `numero_paginas` cambió de texto a número); el script no modifica una base que ya existe.

> Si la otra PC usa otra contraseña, puerto o usuario de PostgreSQL, cámbialos al inicio de `ejecutar.ps1` (sección *Configuracion*).

## Colocar la base de datos a mano (sin el script)
Con **pgAdmin**:
1. Clic derecho en *Databases* → *Create* → *Database…* → nombre `libreria` → *Save*.
2. Clic derecho en `libreria` → *Query Tool* → abrir `database/libreria.sql` → ejecutar (F5).

Con **psql** (desde la carpeta del proyecto):
```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -c "CREATE DATABASE libreria"
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d libreria -f database\libreria.sql
```

> Aunque no cargues el `.sql`, la tabla `libros` se crea sola al arrancar (`spring.jpa.hibernate.ddl-auto=update`); el `.sql` sirve para llevar los libros ya registrados.

## Abrirlo en IntelliJ
1. *File → Open…* → elegir la carpeta del proyecto (la que tiene `pom.xml`).
2. Esperar a que Maven descargue las dependencias.
3. Ejecutar `src/main/java/com/puce/LibreriaApplication.java`.

## Llevar los libros que registres
Antes de copiar el proyecto, doble clic en **`database/exportar_bd.bat`**: vuelve a generar `database/libreria.sql` con los datos actuales.

## Estructura
```
src/main/java/com/puce/
  LibreriaApplication.java      clase principal
  controller/LibroController    GET /libros (lista y búsqueda), GET /libros/nuevo,
                                POST /libros/registrarLibro (con validación),
                                GET /libros/actualizarLibro/{id}
  service/LibroService          guardar, listar, buscar por título/id, validar título repetido
  repository/LibroRepository    JpaRepository<Libro, Long> + consultas derivadas
  entity/Libro                  tabla "libros" + validaciones (@NotBlank, @Size, @Pattern, @Min, @Max)
src/main/resources/
  messages.properties           mensajes de error de conversión (texto en un número)
  templates/index.html          página de inicio
  templates/pages/libroLista.html  lista de libros
  templates/pages/libroForm.html   formulario de registro / actualización
  templates/fragments/nav.html  menú reutilizable y fijo arriba (fragmento "navbar")
database/libreria.sql           copia de la base de datos
docs/Validacion_formularios_SpringBoot.pdf  investigación y guía de estudio
app/libreria.jar                aplicación ya compilada (solo en el zip)
```
