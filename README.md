# 🎮 GameDeals — Gestor de Colección de Videojuegos

Aplicación móvil desarrollada en **Flutter** que permite buscar ofertas de videojuegos en tiempo real mediante la API de **CheapShark** y gestionar una colección personal almacenada en **MongoDB Atlas**.

---

## 👥 Autores

| Nombre | Institución |
|--------|-------------|
| Chang Andre | Escuela Politécnica Nacional |
| Morales Eddy | Escuela Politécnica Nacional |

---

## 📱 Pantallas de la Aplicación

### 1. Dashboard (Inicio)
Pantalla principal con estadísticas en tiempo real de la colección personal:
- Total de juegos guardados
- Precio promedio pagado
- Juegos pendientes de jugar
- Total ahorrado en ofertas

---

### 2. Buscar Ofertas (API CheapShark)
- Búsqueda de juegos por título en tiempo real
- Filtro por tienda (Steam, Epic, GOG, etc.)
- Infinite scrolling con carga progresiva
- Botón para guardar juego directamente en la colección personal
- Validación de duplicados: si el juego ya está guardado, el ícono cambia y se muestra aviso

---

### 3. Mi Colección (CRUD MongoDB)
- Lista de todos los juegos guardados personalmente
- Filtro por estado: Todos / Pendiente / Jugando / Completado
- Pull to refresh para actualizar la lista
- Opciones por juego: **Ver detalle**, **Editar**, **Eliminar**
- Confirmación con AlertDialog antes de eliminar

---

### 4. Detalle del Juego
Dos variantes:
- **Detalle de oferta API**: muestra precio, descuento, tienda y opción de guardar
- **Detalle de juego guardado**: muestra estado, notas personales, precio pagado y ahorro total

---

### 5. Estadísticas
- Métricas de la colección: total, precio promedio, pendientes, ahorrado
- Gráfico de distribución por estado (Pendiente / Jugando / Completado)
- Top 5 mejores descuentos obtenidos
- Desglose de juegos por tienda

---

### 6. Editar Juego
- Cambio de estado: Pendiente → Jugando → Completado
- Campo de notas personales (hasta 500 caracteres)
- Validación de formulario
- SnackBar de confirmación al guardar

---

## 🏗️ Arquitectura del Proyecto

```
lib/
├── main.dart                        # Entry point, Provider, tema Material 3
├── models/
│   ├── saved_game.dart              # Modelo de juego guardado (MongoDB)
│   ├── deal.dart                    # DTO de oferta de CheapShark
│   └── game_store.dart              # Modelo de tienda
├── db/
│   └── mongo_database.dart          # CRUD + índice único + estadísticas
├── services/
│   └── cheapshark_service.dart      # API /deals, /games, /stores
├── providers/
│   └── search_provider.dart         # Estado del infinite scroll
├── pages/
│   ├── home_page.dart               # Dashboard con stats
│   ├── search_page.dart             # Búsqueda + filtros + infinite scroll
│   ├── collection_page.dart         # Mi Colección (CRUD)
│   ├── deal_detail_page.dart        # Detalle de oferta API
│   ├── saved_game_detail_page.dart  # Detalle de juego guardado
│   ├── edit_game_page.dart          # Edición de estado y notas
│   └── stats_page.dart              # Estadísticas detalladas
└── widgets/
    └── game_widgets.dart            # DealCard, SavedGameCard, StatsCard, etc.
```
---

## 🔌 API Externa: CheapShark

**Base URL:** `https://www.cheapshark.com/api/1.0`

| Endpoint | Uso en la app |
|----------|---------------|
| `GET /deals` | Lista paginada de ofertas (infinite scroll) |
| `GET /deals?title=X` | Búsqueda de juegos por título |
| `GET /deals?storeID=X` | Filtro por tienda |
| `GET /stores` | Lista de tiendas activas para los filtros |

---

## 🗄️ Base de Datos: MongoDB Atlas

**Colección:** `saved_games`

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `_id` | String (UUID) | Identificador único propio |
| `cheapSharkId` | String | ID del juego en CheapShark (índice único) |
| `title` | String | Nombre del juego |
| `thumb` | String | URL de miniatura |
| `salePrice` | Double | Precio pagado en oferta |
| `normalPrice` | Double | Precio normal sin descuento |
| `storeName` | String | Nombre de la tienda |
| `status` | String | `pendiente` / `jugando` / `completado` |
| `notes` | String | Notas personales del usuario |
| `savedAt` | String | Fecha de guardado (ISO 8601) |

## ✅ Funcionalidades Implementadas

### Obligatorias
- [x] **CRUD completo en MongoDB Atlas** — Crear, Listar, Editar, Eliminar y Detalle
- [x] **Consumo de API externa CheapShark** — endpoints `/deals`, `/games`, `/stores`
- [x] **Infinite scrolling** — carga progresiva paginada en la pantalla de búsqueda
- [x] **Mínimo 5 pantallas** — Dashboard, Búsqueda, Colección, Detalle, Estadísticas + Edición
- [x] **Diseño Material 3** — tema oscuro/claro automático, colores coherentes
- [x] **Validaciones de formulario** — campos obligatorios con mensajes de error
- [x] **SnackBar** — notificaciones de éxito (verde) y error (rojo) en todas las operaciones
- [x] **AlertDialog** — confirmación antes de eliminar un juego
- [x] **Manejo de errores** — try/catch en todas las operaciones de red y base de datos

### Extras
- [x] **Buscador por título** — búsqueda en tiempo real contra la API de CheapShark
- [x] **Filtro por tienda** — chips horizontales con todas las tiendas activas de CheapShark
- [x] **Pull to refresh** — en Búsqueda, Colección y Estadísticas
- [x] **Estadísticas** — total de juegos, precio promedio, juegos pendientes, total ahorrado
- [x] **Evitar duplicados** — índice único en MongoDB + validación previa en el servicio

---

## 🛠️ Tecnologías Utilizadas

| Tecnología | Versión | Uso |
|------------|---------|-----|
| Flutter | 3.22+ | Framework móvil |
| Dart | 3.0+ | Lenguaje de programación |
| mongo_dart | 0.10.5 | Cliente MongoDB para Dart |
| provider | 6.1.2 | Gestión de estado |
| http | 1.2.0 | Peticiones HTTP a CheapShark |
| uuid | 4.4.0 | Generación de IDs únicos |
| MongoDB Atlas | — | Base de datos en la nube |
| CheapShark API | 1.0 | API pública de ofertas de videojuegos |

---

## 🚀 Instalación y Ejecución

### Prerrequisitos
- Flutter SDK 3.22 o superior
- Dart SDK 3.0 o superior
- Android Studio / VS Code
- Cuenta en MongoDB Atlas

### Pasos

1. Clona el repositorio:
```bash
git clone <url-del-repositorio>
cd flutter_application_1
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Configura tu conexión a MongoDB Atlas en `lib/db/mongo_database.dart`:
```dart
static const String _connectionString =
    'mongodb+srv://<usuario>:<password>@<cluster>.mongodb.net/<base_de_datos>?safeAtlas=true';
```

4. Ejecuta la aplicación:
```bash
flutter run
```

### Generar APK
```bash
flutter build apk --release
```
El APK se genera en: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📂 Dependencias (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
  mongo_dart: ^0.10.5
  provider: ^6.1.2
  uuid: ^4.4.0
```

---

*Escuela Politécnica Nacional — Desarrollo de Aplicaciones Móviles*