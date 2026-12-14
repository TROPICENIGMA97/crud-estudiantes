"""Carga estudiantes ficticios para probar la app: python seed.py"""
from app import crear_app

DATOS = [
    ("226W0001", "Ana", "López Ruiz", "Ingeniería en Sistemas Computacionales", 5, "ana@ejemplo.com"),
    ("226W0002", "Carlos", "Martínez Gómez", "Ingeniería en Sistemas Computacionales", 3, None),
    ("226W0003", "María", "Hernández Cruz", "Ingeniería Industrial", 7, "maria@ejemplo.com"),
    ("226W0004", "José", "Ramírez Torres", "Ingeniería en Gestión Empresarial", 1, None),
]

app = crear_app()
with app.test_client() as c:
    for nc, nombre, apellidos, carrera, sem, email in DATOS:
        r = c.post("/api/estudiantes", json=dict(numero_control=nc, nombre=nombre, apellidos=apellidos,
                                                 carrera=carrera, semestre=sem, email=email))
        print(nc, r.status_code)
