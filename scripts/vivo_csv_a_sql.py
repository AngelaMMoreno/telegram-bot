"""Convierte el volcado del esquema vivo (CSV de pgAdmin con columnas tipo,nombre,definicion,
generado con la consulta de db/vivo/volcado.sql) en un .sql: las funciones tal cual (para
reproducirlas en local) y GRANTs; tablas, restricciones, índices y triggers como comentarios.
Uso: python3 scripts/vivo_csv_a_sql.py volcado.csv db/vivo/AAAA-MM-DD_vivo.sql [--replica salida.sql]"""
import csv
import sys
from collections import defaultdict
from pathlib import Path

def convertir(ruta_csv):
    csv.field_size_limit(10**8)
    filas = list(csv.DictReader(open(ruta_csv, newline='')))
    funciones = sorted((f for f in filas if f['tipo'] == 'funcion'), key=lambda f: f['nombre'])
    firmas = defaultdict(list)
    for f in funciones:
        firmas[f['nombre'].split('(', 1)[0]].append(f['nombre'])
    out = [f'-- Esquema vivo de Aprentix volcado desde pgAdmin ({Path(ruta_csv).name}).',
           '-- No editar: es una instantánea. Las funciones se pueden aplicar tal cual.', '']
    for tipo in ('tabla', 'restriccion', 'indice', 'trigger'):
        for f in sorted((x for x in filas if x['tipo'] == tipo), key=lambda x: x['nombre']):
            out.append(f"-- [{tipo}] {f['nombre']}")
            out += [f'--   {l}' if tipo != 'tabla' else f'-- {l}' for l in f['definicion'].splitlines()]
        out.append('')
    for f in funciones:
        out += [f['definicion'].rstrip() + ';', '']
    for p in sorted((x for x in filas if x['tipo'] == 'permiso'), key=lambda x: x['nombre']):
        nombre, rol = [s.strip() for s in p['nombre'].split('→')]
        for firma in firmas.get(nombre, []):
            out.append(f'GRANT EXECUTE ON FUNCTION public.{firma} TO {rol};')
    return '\n'.join(out) + '\n'


def replica(ruta_csv):
    """SQL que reconstruye en una BBDD vacía el esquema vivo (sin datos), para ensayar
    migraciones en local: extensiones y roles, funciones (sin validar cuerpos), tablas,
    restricciones (PK/UNIQUE antes que FK), índices, triggers y permisos."""
    csv.field_size_limit(10**8)
    filas = list(csv.DictReader(open(ruta_csv, newline='')))
    de = lambda t: sorted((x for x in filas if x['tipo'] == t), key=lambda x: x['nombre'])
    out = ['SET check_function_bodies = off;',
           'CREATE EXTENSION IF NOT EXISTS pgcrypto;', 'CREATE EXTENSION IF NOT EXISTS pg_trgm;',
           'CREATE EXTENSION IF NOT EXISTS vector;']
    roles = {p['nombre'].split('→')[1].strip() for p in de('permiso')}
    out += [f"DO $r$ BEGIN CREATE ROLE {r} NOLOGIN; EXCEPTION WHEN duplicate_object THEN NULL; END $r$;"
            for r in sorted(roles)]
    out += [f['definicion'].rstrip() + ';' for f in de('funcion')]
    import re
    secuencias = sorted({m for t in de('tabla') for m in re.findall(r"nextval\('([^']+)'", t['definicion'])})
    out += [f'CREATE SEQUENCE IF NOT EXISTS {s};' for s in secuencias]
    out += [f"CREATE TABLE public.{t['nombre']} (\n{t['definicion']}\n);" for t in de('tabla')]
    restr = de('restriccion')
    orden = lambda c: 0 if c['definicion'].startswith(('PRIMARY KEY', 'UNIQUE')) else 1
    for c in sorted(restr, key=orden):
        tabla, nombre = c['nombre'].split('.', 1)
        out.append(f"ALTER TABLE {tabla} ADD CONSTRAINT {nombre} {c['definicion']};")
    nombres_restr = {c['nombre'].split('.', 1)[1] for c in restr}
    out += [i['definicion'] + ';' for i in de('indice') if i['nombre'].split('.')[-1] not in nombres_restr]
    out += [t['definicion'] + ';' for t in de('trigger')]
    out += [l for l in convertir(ruta_csv).splitlines() if l.startswith('GRANT ')]
    return '\n'.join(out) + '\n'

if __name__ == '__main__':
    Path(sys.argv[2]).parent.mkdir(parents=True, exist_ok=True)
    Path(sys.argv[2]).write_text(convertir(sys.argv[1]))
    if '--replica' in sys.argv:
        Path(sys.argv[sys.argv.index('--replica') + 1]).write_text(replica(sys.argv[1]))
