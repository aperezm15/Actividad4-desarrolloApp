# Proyecto Carreras

Aplicación para la gestión de carreras universitarias, desarrollada con **Flutter** y **Supabase** siguiendo una **arquitectura hexagonal** (puertos y adaptadores).

## Información académica

| Campo       | Detalle                       |
|-------------|-------------------------------|
| Estudiante  | Alvaro Jesús Pérez Menéndez   |
| Carrera     | Ingeniería de Software        |
| Asignatura  | Desarrollo de App             |

## Funcionalidades

- **Autenticación:** registro con confirmación por correo, inicio de sesión con usuario o correo y cierre de sesión.
- **Usuarios:** crear, consultar, editar y eliminar.
- **Carreras:** crear, consultar (con buscador y detalle), editar y eliminar.
- **Reportes parametrizados:**
  1. *Carreras por universidad y valor de semestre* (`reporte_carreras_por_universidad`): parámetros universidad (opcional), valor mínimo y valor máximo. Muestra cada carrera con su costo total estimado.
  2. *Resumen por universidad* (`reporte_resumen_por_universidad`): parámetros nivel de formación y acreditación (opcionales). Muestra total de carreras, valor promedio, mínimo y máximo del semestre y promedio de créditos.

## Tecnologías

- Flutter (Dart) y `provider` para el estado
- Supabase: PostgreSQL, Auth, RLS y funciones RPC
- `flutter_dotenv` para las variables de entorno

## Arquitectura

Cada funcionalidad se divide en cuatro capas:

- **domain:** entidades y puertos (interfaces). No depende de Flutter ni de Supabase.
- **application:** casos de uso y reglas de validación.
- **infrastructure:** adaptadores que implementan los puertos con Supabase.
- **presentation:** pantallas y controladores de estado.

Las dependencias apuntan siempre hacia el dominio. El único lugar donde se conecta cada puerto con su adaptador es `lib/main.dart`.

```
lib/
├── core/            # configuración, errores y utilidades
├── features/
│   ├── auth/
│   ├── usuarios/
│   ├── carreras/
│   └── reportes/    # cada una con domain / application / infrastructure / presentation
└── main.dart
```

## Base de datos

El esquema completo está en [`supabase/schema.sql`](supabase/schema.sql) y los datos de ejemplo en [`supabase/seed.sql`](supabase/seed.sql).

- **carreras:** id, nombre, num_creditos, num_asignaturas, num_semestres, nivel_formacion, titulo, valor_semestre, universidad, es_acreditada, perfiles, area_conocimiento.
- **usuarios:** id, username, nombre, email. La contraseña la gestiona Supabase Auth, que la almacena cifrada en `auth.users`.
- **Funciones SQL:** `handle_new_user` (trigger), `email_por_username`, `eliminar_usuario` y las dos de reportes.

## Seguridad

- Políticas RLS: solo los usuarios autenticados acceden a los datos.
- Las funciones de reportes usan `security invoker` y solo las ejecutan usuarios autenticados.
- Las claves van en `.env`, que no se sube al repositorio. Solo se usa la clave `anon`; la `service_role` nunca está en la aplicación.

## Requisitos

- Flutter SDK (`flutter doctor` sin errores) y Git
- Un proyecto en [Supabase](https://supabase.com)

## Configuración y ejecución

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/TU_USUARIO/gestion-carreras.git
   cd gestion-carreras
   ```
2. En Supabase, ejecutar en el **SQL Editor** `supabase/schema.sql` y, opcionalmente, `supabase/seed.sql`.
3. En Supabase, en **Authentication → Providers → Email**, dejar activada la opción **Confirm email**.
4. Crear el archivo de variables de entorno:
   ```bash
   cp .env.example .env
   ```
   En Windows (PowerShell): `copy .env.example .env`
5. Completar el `.env` con los datos de **Project Settings → API**:
   ```
   SUPABASE_URL=https://xxxxxxxx.supabase.co
   SUPABASE_ANON_KEY=tu_anon_key
   ```
   > La URL va sin barra final, sin `/rest/v1` y sin comillas.
6. Instalar dependencias y ejecutar:
   ```bash
   flutter pub get
   flutter run -d chrome
   ```

## Pruebas

```bash
flutter test
```

Las pruebas unitarias usan repositorios falsos, por lo que no necesitan conexión a Supabase. Cubren los casos de uso de autenticación, usuarios, carreras y reportes, y la pantalla de inicio de sesión.

## Estado del proyecto

- [x] Fase 1: instalación y configuración
- [x] Fase 2: dominio y autenticación
- [x] Fase 3: CRUD de usuarios
- [x] Fase 4: CRUD de carreras
- [x] Fase 5: reportes parametrizados
- [x] Fase 6: pruebas y entrega final