# Casos de Uso del Proyecto Isolcruz

A continuación, se describen a detalle los Casos de Uso principales de la aplicación, basándose en el funcionamiento real requerido tanto para el flujo del Administrador como para el del Empleado.

---

## 1. Módulo del Administrador (Admin)

El rol de Administrador es gestionado y asegurado directamente a través de _Firebase Cloud Functions_ (asignando el Claim o parámetro de `role: admin` y `isolcruz.almuerzo: true` a una cuenta registrada). Una vez autenticado, el administrador tiene acceso a un Panel o Sidebar exclusivo.

### 1.1 Dashboard (Inicio) y Control de Tesorería

- **Resumen de Deudores (Vista por defecto)**: Al ingresar a la pantalla inicial del panel, el administrador observa automáticamente la lista de empleados que mantienen una deuda activa por consumo de almuerzos, junto con la cantidad exacta de bolivianos (Bs) que deben.
- **Métricas**: Indicadores básicos como pedidos realizados hoy, cantidad de empleados registrados, etc.

### 1.2 Gestión de Inventario (Platos Habituales)

- **CRUD de Platos**: El sistema permite Crear, Leer, Actualizar y Eliminar (CRUD) los diferentes platos del restaurante o concesionario.
- **Categorización Estricta**: Cada plato creado se clasifica obligatoriamente como `Segundo`, `Sopa`, `Postre` o `Refresco`.
- **Manejo Dinámico de Precios**: Se le asigna a cada plato un precio base y un costo "extra" para manejar casuísticas como:
  - Un combo genérico de (sopa, segundo, refresco) vale 14 Bs. Si se elige solo el segundo, el costo se mantiene en 14 Bs.
  - Si un plato es especial (ej. Chancho al horno), el plato principal cuesta 14 Bs, pero la sopa se cobra como un extra de +4 Bs.
  - Si un empleado pide estrictamente solo sopa, tiene un valor fijo parametrizado en Firebase (ej. 4 Bs).

### 1.3 Planificación del Menú Diario

- **Selección del Menú**: De la lista de Platos Habituales, el administrador selecciona diariamente un mínimo de 3 opciones (y cualquier cantidad superior si así lo desea).
- **Activación**: Al habilitar estos platos, instantáneamente quedan "a disposición" para que el personal pueda seleccionarlos desde su teléfono.

### 1.4 Solicitud de Almuerzos (Historial de Pedidos)

- **Visualización de Solicitudes**: Interfaz con filtros (Por día, por semana, por mes) para observar las últimas solicitudes ingresadas por los empleados.
- **Pedidos Masivos y por Terceros**: Dado que algunos empleados pueden olvidar pedir o carecen de su dispositivo, el administrador cuenta con una interfaz masiva. Desde aquí, filtra a varios empleados simultáneamente y selecciona el almuerzo que desea cada uno de forma individual. La aplicación calculará correctamente el precio del ticket de cada uno.

### 1.5 Gestión de Cobros y Deudas

- **Cobro Específico**: El administrador no sólo cobra "la totalidad de la deuda". Como es común que el empleado disponga de una fracción del efectivo, el administrador puede entrar al perfil de un usuario, revisar ticket por ticket, y seleccionar únicamente los almuerzos de ciertas fechas que van a ser pagados.
- **Liquidación**: Al registrar el pago parcial o total, los tickets seleccionados pasan a estado `pagado`, y se descuenta el monto de la deuda total mostrada al empleado.

### 1.6 Gestión de Personal

- **Inhabilitación de Personal**: Posibilidad de inhabilitar empleados en la aplicación (cortarles el servicio), de modo que no puedan solicitar más almuerzos hasta ser reactivados.
- **Aprobación del App**: Validar o asignar el parámetro interno `isolcruz.almuerzo: true` para que los nuevos registros puedan entrar en el sistema.

---

## 2. Módulo de Empleados (Personal)

Todo usuario que ingresa con cuenta de Google (y potencialmente Apple en el futuro) asume rol de Empleado de forma predeterminada, condicionado a que el administrador le haya otorgado acceso. Su interfaz principal se maneja a través de un _Bottom Navigation Bar_.

### 2.1 Menú de Inicio (Home)

- **Solicitar Almuerzo**: El empleado visualiza el menú del día que dispuso el administrador.
- **Armado de Ticket**: El empleado marca qué desea consumir (Segundo, y opcionalmente sopas, postres o refrescos) y el sistema calcula su total en base a la casuística de precios. Al enviar el pedido, este se añade automáticamente a su historial y se incrementa su deuda.

### 2.2 Almuerzos Solicitados (Historial)

- **Registro de Consumo**: Pantalla donde el empleado puede verificar qué fue lo que pidió en fechas pasadas y en el día actual.

### 2.3 Estado de Cuenta (Mis Deudas)

- **Transparencia Financiera**: Interfaz que refleja la cantidad exacta total en Bs que el empleado le debe a la empresa.
- **Desglose de Deuda**: Debajo del número total, la interfaz lista de manera minuciosa cada almuerzo específico (y su fecha) que compone la deuda, para que el usuario sepa exactamente qué almuerzos aún no ha pagado.

### 2.4 Perfil de Usuario

- **Configuraciones**: Opciones de cuenta y la funcionalidad para Cerrar Sesión.

---

## 3. Consideraciones Técnicas Transversales

- **Control de Tiempo y Fechas (Auditoría)**: Por requerimiento estricto de la base de datos, cada documento y solicitud creada en el ecosistema (Firestore) incluye automáticamente un parámetro `created_at` (utilizando la fecha inamovible del servidor o _Server Timestamp_) para garantizar la integridad histórica. Así mismo, cada vez que un registro se altera, el sistema escribe en un campo `updated_at`.
- **Identidad y Accesos**: La autenticación descansa sobre Google Sign-In. Las reglas de Firestore, combinadas con los Custom Claims, bloquean operaciones privilegiadas impidiendo que un empleado modifique precios o marque sus propios tickets como pagados.
