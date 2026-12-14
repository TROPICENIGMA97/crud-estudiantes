import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from app import crear_app  # noqa: E402

ANA = {
    "numero_control": "226w0001",
    "nombre": "Ana",
    "apellidos": "López Ruiz",
    "carrera": "Ingeniería en Sistemas Computacionales",
    "semestre": 5,
    "email": "ana@ejemplo.com",
}


@pytest.fixture
def cliente(tmp_path):
    app = crear_app(str(tmp_path / "prueba.db"))
    app.testing = True
    return app.test_client()


def test_alta_y_consulta(cliente):
    r = cliente.post("/api/estudiantes", json=ANA)
    assert r.status_code == 201
    assert r.get_json()["numero_control"] == "226W0001"
    r = cliente.get("/api/estudiantes/226w0001")
    assert r.status_code == 200
    assert r.get_json()["carrera"] == "Ingeniería en Sistemas Computacionales"


def test_no_permite_duplicados(cliente):
    cliente.post("/api/estudiantes", json=ANA)
    assert cliente.post("/api/estudiantes", json=ANA).status_code == 409


def test_validaciones(cliente):
    r = cliente.post("/api/estudiantes", json={**ANA, "semestre": 20, "email": "malo", "nombre": ""})
    assert r.status_code == 400
    assert set(r.get_json()["campos"]) == {"semestre", "email", "nombre"}
    r = cliente.post("/api/estudiantes", json={**ANA, "numero_control": "12"})
    assert "numero_control" in r.get_json()["campos"]


def test_listar_y_buscar(cliente):
    cliente.post("/api/estudiantes", json=ANA)
    cliente.post("/api/estudiantes", json={**ANA, "numero_control": "226w0002", "nombre": "Beto", "apellidos": "Díaz"})
    assert len(cliente.get("/api/estudiantes").get_json()) == 2
    res = cliente.get("/api/estudiantes?q=beto").get_json()
    assert [e["nombre"] for e in res] == ["Beto"]


def test_cambio(cliente):
    cliente.post("/api/estudiantes", json=ANA)
    r = cliente.put("/api/estudiantes/226w0001", json={"semestre": 6, "numero_control": "OTRO1234"})
    assert r.status_code == 200
    assert r.get_json()["semestre"] == 6
    assert r.get_json()["numero_control"] == "226W0001"
    assert cliente.put("/api/estudiantes/226w0001", json={"nombre": " "}).status_code == 400
    assert cliente.put("/api/estudiantes/NOEXISTE1", json={"semestre": 2}).status_code == 404


def test_baja(cliente):
    cliente.post("/api/estudiantes", json=ANA)
    assert cliente.delete("/api/estudiantes/226w0001").status_code == 204
    assert cliente.get("/api/estudiantes/226w0001").status_code == 404
    assert cliente.delete("/api/estudiantes/226w0001").status_code == 404
