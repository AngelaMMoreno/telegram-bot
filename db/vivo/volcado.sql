-- Volcado de solo lectura del esquema vivo de Aprentix (no modifica nada).
-- pgAdmin → Query Tool → abrir este fichero → F5 → botón «Save results to file» (CSV).
SELECT 'funcion' AS tipo,
       p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')' AS nombre,
       pg_get_functiondef(p.oid) AS definicion
  FROM pg_proc p
 WHERE p.pronamespace = 'public'::regnamespace
   AND p.prokind IN ('f', 'p')
   AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.objid = p.oid AND d.deptype = 'e')
UNION ALL
SELECT 'tabla', c.relname,
       string_agg(a.attname || ' ' || format_type(a.atttypid, a.atttypmod)
                  || CASE WHEN a.attnotnull THEN ' NOT NULL' ELSE '' END
                  || CASE WHEN a.attgenerated = 's' THEN ' GENERATED ALWAYS AS (' ELSE '' END
                  || COALESCE(CASE WHEN a.attgenerated = 's' THEN '' ELSE ' DEFAULT ' END
                              || pg_get_expr(ad.adbin, ad.adrelid), '')
                  || CASE WHEN a.attgenerated = 's' THEN ') STORED' ELSE '' END,
                  E',\n' ORDER BY a.attnum)
  FROM pg_class c
  JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
  LEFT JOIN pg_attrdef ad ON ad.adrelid = c.oid AND ad.adnum = a.attnum
 WHERE c.relnamespace = 'public'::regnamespace AND c.relkind = 'r'
 GROUP BY c.relname
UNION ALL
SELECT 'restriccion', conrelid::regclass::text || '.' || conname, pg_get_constraintdef(oid)
  FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace
UNION ALL
SELECT 'indice', indexrelid::regclass::text, pg_get_indexdef(indexrelid)
  FROM pg_index
 WHERE indrelid IN (SELECT oid FROM pg_class WHERE relnamespace = 'public'::regnamespace)
UNION ALL
SELECT 'trigger', tgrelid::regclass::text || '.' || tgname, pg_get_triggerdef(oid)
  FROM pg_trigger
 WHERE NOT tgisinternal
   AND tgrelid IN (SELECT oid FROM pg_class WHERE relnamespace = 'public'::regnamespace)
UNION ALL
SELECT 'permiso', routine_name || ' → ' || grantee, string_agg(privilege_type, ', ')
  FROM information_schema.routine_privileges
 WHERE routine_schema = 'public' AND grantee NOT IN ('postgres', 'PUBLIC')
 GROUP BY routine_name, grantee
ORDER BY 1, 2;
