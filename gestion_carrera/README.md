# Proyecto Carreras

Aplicación móvil/web para la gestión de carreras universitarias, desarrollada con **Flutter** y **Supabase** siguiendo una **arquitectura hexagonal** (puertos y adaptadores).

## Información académica

| Campo       | Detalle                       |
|-------------|-------------------------------|
| Estudiante  | Alvaro Jesús Pérez Menéndez   |
| Carrera     | Ingeniería de Software        |
| Asignatura  | Desarrollo de App             |

## Tecnologías

- Flutter (Dart)
- Supabase (PostgreSQL, Auth, RLS, funciones RPC)
- flutter_dotenv (variables de entorno)

## Arquitectura

El proyecto está organizado por funcionalidad, y cada una se divide en capas:

- **domain**: entidades y puertos (interfaces). No depende de Flutter ni de Supabase.
- **application**: casos de uso.
- **infrastructure**: adaptadores que implementan los puertos con Supabase.
- **presentation**: pantallas y manejo de estado.

```
lib/
├── core/
│   ├── config/
│   └── errors/
├── features/
│   ├── auth/
│   ├── carreras/
│   └── reportes/
└── main.dart
```

## Base de datos

El esquema completo está en [`supabase/schema.sql`](supabase/schema.sql).

- **carreras**: id, nombre, num_creditos, num_asignaturas, num_semestres, nivel_formacion, titulo, valor_semestre, universidad, es_acreditada, perfiles, area_conocimiento.
- **usuarios**: id, username, nombre, email (la contraseña es gestionada y cifrada por Supabase Auth).
- **Reportes**: 2 reportes parametrizados implementados como funciones SQL (RPC).

La seguridad se controla con políticas RLS (Row Level Security).

## Requisitos

- Flutter SDK instalado (`flutter doctor` sin errores)
- Git
- Un proyecto creado en [Supabase](https://supabase.com)

## Configuración y ejecución

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/TU_USUARIO/gestion-carreras.git
   cd gestion_carreras
   ```
2. Crear el archivo de variables de entorno:
   ```bash
   cp .env.example .env
   ```
   En Windows (PowerShell): `copy .env.example .env`
3. Completar el `.env` con los datos de **Project Settings → API** en Supabase:
   ```
   SUPABASE_URL=https://xxxxxxxx.supabase.co
   SUPABASE_ANON_KEY=tu_anon_key
   ```
   > La URL va sin barra final, sin `/rest/v1` y sin comillas.
4. Ejecutar el contenido de `supabase/schema.sql` en el **SQL Editor** de Supabase.
5. Instalar dependencias y ejecutar:
   ```bash
   flutter pub get
   flutter run -d chrome
   ```

## Estado del proyecto

- [x] Fase 1: instalación y configuración
- [x] Fase 2: dominio y autenticación
- [x] Fase 3: CRUD de usuarios
- [x] Fase 4: CRUD de carreras
- [ ] Fase 5: reportes parametrizados
- [ ] Fase 6: pruebas y entrega final