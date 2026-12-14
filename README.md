<p align="center">
  <img src="assets/crud-banner.svg" alt="CRUD de estudiantes — Móvil + Web" width="100%">
</p>

# CRUD de estudiantes

App **móvil y web** para altas, bajas, consultas y cambios de registros de alumnos. El frontend está hecho en **Flutter** y consume una API REST en **Flask** que guarda los datos en **SQLite**.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?logo=flask&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)

## Funciones

- **Alta** de estudiantes con validación de campos (en la app y en el servidor).
- **Consulta** de la lista con búsqueda por número de control, nombre o apellidos.
- **Cambio** de datos (el número de control no se puede modificar).
- **Baja** con confirmación.
- Diseño adaptable: funciona en celular Android y en navegador.

## Estructura

```
backend/                 # API REST (Flask + SQLite)
├── app.py               # Rutas y validaciones
├── seed.py              # Datos de prueba
└── tests/test_api.py    # Pruebas con pytest
app/                     # Cliente Flutter
└── lib/
    ├── main.dart
    ├── models/estudiante.dart
    ├── services/api_service.dart
    └── screens/
        ├── lista_screen.dart   # Lista, búsqueda y baja
        └── form_screen.dart    # Alta y cambio
```

## API

| Método | Ruta | Acción |
|---|---|---|
| GET | `/api/estudiantes?q=texto` | Listar / buscar |
| GET | `/api/estudiantes/<numero_control>` | Consultar uno |
| POST | `/api/estudiantes` | Alta |
| PUT | `/api/estudiantes/<numero_control>` | Cambio |
| DELETE | `/api/estudiantes/<numero_control>` | Baja |

Ejemplo de alta:

```json
{
  "numero_control": "226W0001",
  "nombre": "Ana",
  "apellidos": "López Ruiz",
  "carrera": "Ingeniería en Sistemas Computacionales",
  "semestre": 5,
  "email": "ana@ejemplo.com"
}
```

## Cómo ejecutarlo

### 1. Backend

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate        # Windows  (Linux/Mac: source .venv/bin/activate)
pip install -r requirements.txt
python seed.py                # opcional: datos de prueba
python app.py                 # http://localhost:5000
```

### 2. App Flutter

```bash
cd app
flutter create . --project-name crud_estudiantes --platforms android,web
flutter pub get
flutter run -d chrome         # web
flutter run                   # emulador o celular Android
```

- En **web** la app usa `http://localhost:5000`.
- En el **emulador de Android** usa `http://10.0.2.2:5000` (la PC vista desde el emulador).
- En un **celular físico** pasa la IP de tu PC:
  `flutter run --dart-define=API_URL=http://192.168.1.50:5000`

## Pruebas

```bash
cd backend && pip install -r requirements-dev.txt && pytest
cd app && flutter test
```

## Autor

**Ulises Camacho Pérez** — Ingeniería en Sistemas Computacionales, ITSZ
[@TROPICENIGMA97](https://github.com/TROPICENIGMA97) · uxamp9769@gmail.com

## Licencia

MIT
