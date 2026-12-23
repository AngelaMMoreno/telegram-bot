import csv
import tempfile
import unittest
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from vivo_csv_a_sql import convertir

CUERPO = ("CREATE OR REPLACE FUNCTION public.f(a integer)\n RETURNS text\n LANGUAGE sql\n"
          "AS $function$ SELECT 'a, \"b\"'\n || 'c' $function$\n")

class VivoCsv(unittest.TestCase):
    def test_funciones_literales_y_resto_comentado(self):
        with tempfile.TemporaryDirectory() as d:
            ruta = Path(d) / 'v.csv'
            with open(ruta, 'w', newline='') as f:
                w = csv.writer(f)
                w.writerow(['tipo', 'nombre', 'definicion'])
                w.writerow(['tabla', 'preguntas', 'id uuid NOT NULL,\nenunciado text NOT NULL'])
                w.writerow(['funcion', 'f(a integer)', CUERPO])
                w.writerow(['permiso', 'f → web_user', 'EXECUTE'])
            sql = convertir(ruta)
        self.assertIn(CUERPO.rstrip() + ';', sql)
        self.assertIn('-- enunciado text NOT NULL', sql)
        self.assertNotIn('\nid uuid', sql)
        self.assertIn('GRANT EXECUTE ON FUNCTION public.f(a integer) TO web_user;', sql)

if __name__ == '__main__':
    unittest.main()
