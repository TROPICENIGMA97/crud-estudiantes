"""API REST del CRUD de estudiantes (Flask + SQLite)."""
import os
import re
import sqlite3

from flask import Flask, g, jsonify, request
from flask_cors import CORS

CAMPOS = ("numero_control", "nombre", "apellidos", "carrera", "semestre", "email")
RE_CONTROL = re.compile(r"^[A-Za-z0-9]{8,10}$")
RE_EMAIL = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


def crear_app(db_path=None):
    app = Flask(__name__)
    app.config["DB_PATH"] = db_path or os.environ.get("DB_PATH", "estudiantes.db")
    app.json.ensure_ascii = False
    CORS(app)

    def db():
        if "db" not in g:
            g.db = sqlite3.connect(app.config["DB_PATH"])
            g.db.row_factory = sqlite3.Row
        return g.db

    @app.teardown_appcontext
    def cerrar_db(_exc):
        conn = g.pop("db", None)
        if conn is not None:
            conn.close()

    with app.app_context():
        db().execute(
            """CREATE TABLE IF NOT EXISTS estudiantes (
                   id INTEGER PRIMARY KEY AUTOINCREMENT,
                   numero_control TEXT NOT NULL UNIQUE,
                   nombre TEXT NOT NULL,
                   apellidos TEXT NOT NULL,
                   carrera TEXT NOT NULL,
                   semestre INTEGER NOT NULL CHECK (semestre BETWEEN 1 AND 14),
                   email TEXT
               )"""
        )
        db().commit()

    def validar(datos, parcial=False):
        errores = {}
        for campo in ("numero_control", "nombre", "apellidos", "carrera", "semestre"):
            if not parcial and not str(datos.get(campo, "")).strip():
                errores[campo] = "Campo obligatorio"
        nc = datos.get("numero_control")
        if nc and not RE_CONTROL.match(str(nc).strip()):
            errores["numero_control"] = "Debe tener de 8 a 10 letras o números"
        if "semestre" in datos and str(datos["semestre"]).strip():
            try:
                sem = int(datos["semestre"])
                if not 1 <= sem <= 14:
                    raise ValueError
            except (TypeError, ValueError):
                errores["semestre"] = "Debe ser un número entre 1 y 14"
        email = datos.get("email")
        if email and not RE_EMAIL.match(str(email).strip()):
            errores["email"] = "Correo no válido"
        return errores

    def limpiar(datos):
        out = {}
        for campo in CAMPOS:
            if campo in datos:
                valor = datos[campo]
                if campo == "semestre":
                    out[campo] = int(valor)
                else:
                    out[campo] = (str(valor).strip() or None) if valor is not None else None
        if out.get("numero_control"):
            out["numero_control"] = out["numero_control"].upper()
        return out

    def a_dict(fila):
        return {k: fila[k] for k in ("id",) + CAMPOS}

    def buscar(numero_control):
        return db().execute(
            "SELECT * FROM estudiantes WHERE numero_control = ?", (numero_control.upper(),)
        ).fetchone()

    @app.get("/api/salud")
    def salud():
        return jsonify(ok=True)

    @app.get("/api/estudiantes")
    def listar():
        q = request.args.get("q", "").strip()
        sql = "SELECT * FROM estudiantes"
        params = ()
        if q:
            sql += " WHERE numero_control LIKE ? OR nombre LIKE ? OR apellidos LIKE ?"
            params = (f"%{q}%",) * 3
        filas = db().execute(sql + " ORDER BY apellidos, nombre", params).fetchall()
        return jsonify([a_dict(f) for f in filas])

    @app.get("/api/estudiantes/<numero_control>")
    def obtener(numero_control):
        fila = buscar(numero_control)
        if not fila:
            return jsonify(error="Estudiante no encontrado"), 404
        return jsonify(a_dict(fila))

    @app.post("/api/estudiantes")
    def crear():
        datos = request.get_json(silent=True) or {}
        errores = validar(datos)
        if errores:
            return jsonify(error="Datos inválidos", campos=errores), 400
        e = limpiar(datos)
        if buscar(e["numero_control"]):
            return jsonify(error="Ya existe un estudiante con ese número de control"), 409
        db().execute(
            "INSERT INTO estudiantes (numero_control, nombre, apellidos, carrera, semestre, email)"
            " VALUES (?, ?, ?, ?, ?, ?)",
            tuple(e.get(c) for c in CAMPOS),
        )
        db().commit()
        return jsonify(a_dict(buscar(e["numero_control"]))), 201

    @app.put("/api/estudiantes/<numero_control>")
    def actualizar(numero_control):
        if not buscar(numero_control):
            return jsonify(error="Estudiante no encontrado"), 404
        datos = request.get_json(silent=True) or {}
        datos.pop("numero_control", None)  # el número de control no se cambia
        errores = validar(datos, parcial=True)
        if errores:
            return jsonify(error="Datos inválidos", campos=errores), 400
        for campo in ("nombre", "apellidos", "carrera"):
            if campo in datos and not str(datos[campo] or "").strip():
                return jsonify(error="Datos inválidos", campos={campo: "Campo obligatorio"}), 400
        cambios = limpiar(datos)
        if cambios:
            asignaciones = ", ".join(f"{c} = ?" for c in cambios)
            db().execute(
                f"UPDATE estudiantes SET {asignaciones} WHERE numero_control = ?",
                (*cambios.values(), numero_control.upper()),
            )
            db().commit()
        return jsonify(a_dict(buscar(numero_control)))

    @app.delete("/api/estudiantes/<numero_control>")
    def eliminar(numero_control):
        if not buscar(numero_control):
            return jsonify(error="Estudiante no encontrado"), 404
        db().execute("DELETE FROM estudiantes WHERE numero_control = ?", (numero_control.upper(),))
        db().commit()
        return "", 204

    return app


if __name__ == "__main__":
    # host 0.0.0.0 para que el emulador o el celular en la misma red puedan conectarse
    crear_app().run(host="0.0.0.0", port=5000, debug=True)
