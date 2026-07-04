# Documentación del Proyecto: Isolcruz (Gestión de Almuerzos)

## 1. Introducción
El proyecto **Isolcruz** es una aplicación multiplataforma (enfocada en Móvil y Tablet) escrita en Flutter para la gestión interna de almuerzos corporativos de la empresa. La aplicación está construida utilizando una **Arquitectura Limpia / Hexagonal** dividida por características (Feature-driven), empleando **Riverpod** para el manejo del estado global y reactivo, y **Firebase** como infraestructura principal (Firestore, Auth y Cloud Functions). 

El sistema cuenta con dos roles claramente segmentados:
* **Administrador**: Control total sobre el menú, reportes, cobros de deudas, y roles de acceso.
* **Empleado**: Interfaz práctica para consultar menús, hacer pedidos y verificar su estado de cuenta personal.

---

## 2. Diagrama de Estructura de Archivos (Arquitectura)
La aplicación fue diseñada priorizando la mantenibilidad, escalabilidad y separación de responsabilidades. La lógica de negocio está completamente separada de las implementaciones visuales.

```text
lib/
├── config/                  # Configuraciones y Constantes Globales
│   ├── env.dart             # Variables de entorno 
│   ├── router/              # Configuración de enrutamiento estricto (GoRouter)
│   └── theme/               # Diseño y Tema visual (colores, paletas, tipografías)
├── core/                    # Utilidades y código base (independiente del negocio)
│   ├── constants/           # Constantes (nombres de colecciones de Firebase, keys)
│   ├── exceptions/          # Manejo de excepciones personalizadas para manejo de errores
│   └── utils/               # Funciones utilitarias (formateos de fecha, texto, etc)
├── data/                    # Capa de datos (Implementación técnica)
│   ├── models/              # Modelos de datos (Serialización/Deserialización Firebase)
│   └── repositories/        # Implementación técnica de los servicios hacia Firebase
├── domain/                  # Capa de dominio (Contratos del ecosistema)
│   ├── entities/            # Entidades puras de lógica de negocio (independientes)
│   └── repositories/        # Interfaces abstractas de repositorios
└── presentation/            # Capa de presentación (Interfaces, Estados, Riverpod)
    ├── admin/               # Módulo Administrador Completo
    │   ├── dashboard/       # Métricas y KPIs globales
    │   ├── layout/          # Estructura principal con BottomNavigationBar
    │   ├── meals/           # CRUD de listado de platos genéricos
    │   ├── menu/            # Configuración de los menús específicos para el día
    │   ├── orders/          # Monitoreo de pedidos y creación de pedidos masivos
    │   ├── payments/        # Liquidación y estado de cobros del personal
    │   ├── personnel/       # Control de roles, accesos y activaciones
    │   └── settings/        # Configuraciones globales del admin
    ├── auth/                # Módulo de Autenticación Centralizada
    │   ├── providers/       # Proveedores de estado para Auth
    │   └── screens/         # Interfaces de login y control de espera
    ├── employee/            # Módulo de Empleado
    │   ├── debts/           # Vista detallada del estado de cuenta de sus almuerzos
    │   ├── history/         # Historial histórico de pedidos realizados
    │   ├── home/            # Selección rápida del menú del día
    │   ├── layout/          # Layout principal de empleado 
    │   └── profile/         # Opciones visuales y desconexión
    └── shared/              # GLOBAL UI KIT & Funciones compartidas
        ├── providers/       # Proveedores transversales (Theme)
        └── widgets/         # Componentes base diseñados para reuso
```

---

## 3. Componentes del Global UI Kit (`shared/widgets`)
Con el objetivo de unificar por completo la experiencia de usuario (UX) en todas las pantallas del sistema, se desarrolló una librería centralizada de *Widgets* que controlan tanto el diseño de la empresa como los flujos de asincronía.

- **`CustomButton`**: Un botón dinámico que acepta estado de carga (`isLoading`), y maneja sus propios estilos como primario, secundario y de solo texto.
- **`CustomCard`**: Marco central estandarizado para tablas, ítems de listas, con capacidad de sombra y selección de borde (borde verde cuando se resalta un pago, por ejemplo).
- **`CustomLoader`**: Pantalla o sección de carga estándar que permite acompañarse de texto de contexto (ej. "Cargando personal...").
- **`CustomErrorWidget`**: Interfaz de falla estandarizada que incorpora por defecto un botón de "Reintentar" conectado nativamente a la lógica de *refresco de Riverpod* (`ref.invalidate()`).
- **`CustomTextField` / `CustomDropdown`**: Componentes de formulario unificados y con control de validaciones.
- **`CustomSnackbar`**: Servicio de invocación unificado para validación visual de acciones correctas (Color verde) y errores (Color rojo).

Adicionalmente a nivel lógico visual se usa constantemente `RefreshIndicator` en conjunto con `AlwaysScrollableScrollPhysics` en cada pantalla que presente datos vivos.

---

## 4. Descripción de los Módulos y Screens

### 4.1 Módulo de Autenticación (`auth/`)
Gestiona de forma estricta los requisitos de entrada de cada usuario (empleado o admin) con validaciones directas contra el esquema de base de datos de Firebase:
- **`LoginScreen`**: Pantalla inicial con Google SignIn.
- **`PendingApprovalScreen`**: Pantalla de detención, el sistema de Isolcruz requiere explícitamente el flag `isolcruz.almuerzo: true` dentro de Firestore para que un operario acceda.
- **`InactiveScreen`**: Pantalla que bloquea de todo acceso a la cuenta cuando un admin marca temporal o permanentemente una cuenta con `isActive: false`.

### 4.2 Módulo de Administración (`admin/`)
Flujo de trabajo para la persona a cargo del casino/almuerzo. Consta de diferentes partes:
- **Dashboard (`AdminDashboardScreen`)**: Pantalla de primer impacto. Renderiza 3 KPIs fundamentales: total de empleados, órdenes de hoy y dinero total en deuda. También visualiza rápidamente una tabla directa de todos los deudores y su monto.
- **Gestión de Platos (`AdminMealsScreen` / `AdminMealForm`)**: Listado base de todo el recetario de la empresa. Diferencia platos por categoría ("Segundo", "Sopa", etc) y establece el precio base.
- **Menú del Día (`AdminMenuScreen`)**: Todos los días el administrador entra aquí para activar (Check verde) cuáles del inventario global estarán expuestos hoy al personal.
- **Pedidos (`AdminOrdersScreen` / `AdminBulkOrderScreen`)**: Un gestor visual de todos los pedidos ingresados. Incluye funcionalidad de 'Solicitud Masiva' si el admin precisa ordenar para alguien que no puede hacerlo por sí mismo temporalmente.
- **Cobros (`AdminPaymentsScreen` / `AdminPaymentDetailScreen`)**: Control de tesorería del sistema. Un flujo que asume selección individual o en bloque de almuerzos y marca en el Firestore las órdenes como pagadas reduciendo la deuda total.
- **Personal (`AdminPersonnelScreen`)**: Centro de control de recursos humanos. Muestra empleados, deudas consolidadas y dos switch cruciales para: Conceder/revocar permiso para usar la app, y suspender personal inactivo.

### 4.3 Módulo de Empleado (`employee/`)
Interfaz pulida y sencilla para agilizar las operaciones del empleado sin sobrecarga visual:
- **Inicio / Pedido (`EmployeeHomeScreen`)**: Visualiza qué activó el administrador para el día de hoy. El empleado elige su menú (uno o más platos o aditamentos) y procesa su pedido con un solo botón en la barra inferior calculando su total en bolivianos (Bs).
- **Mi Historial (`EmployeeHistoryScreen`)**: Tarjetas apiladas mostrando qué solicitó, en qué fecha, y una píldora visual marcando si la solicitud se encuentra ya `PAGADA` o pendiente `DEUDA`.
- **Mis Deudas (`EmployeeDebtsScreen`)**: Consolida la deuda actual del empleado en la parte superior. Lista pormenorizadamente cuáles tickets específicos del historial componen este monto no liquidado.
- **Perfil (`EmployeeProfileScreen`)**: Acceso simplificado al Dark/Light Mode y al botón estandarizado de `Cerrar Sesión`.
