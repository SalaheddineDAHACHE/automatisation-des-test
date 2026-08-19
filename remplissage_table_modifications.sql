SET search_path = mlrnom;   -- le(s) schéma(s) à privilégier

CREATE OR REPLACE FUNCTION copy_to_modification(
    p_src_schema   TEXT,          -- schéma source
    p_src_table    TEXT,          -- table source
    p_tgt_schema   TEXT,          -- schéma cible
    p_tgt_table    TEXT,          -- table cible
    p_key_col      TEXT,          -- colonne d’identité source (ex. 'id_cana')
    p_target_key   TEXT,          -- colonne cible où copier la clé (ex. 'id_prod')
    p_excl_cols    TEXT[] DEFAULT ARRAY[]::integer[]   -- colonnes à ignorer (ex. timestamps)
)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_src_cols   TEXT;   -- colonnes à copier depuis la source (hors clé)
    v_set_clause TEXT;   -- clause SET pour l’UPDATE (exclut les colonnes d’identité)
    v_sql        TEXT;
BEGIN
    -----------------------------------------------------------------
    -- 1️⃣ Colonnes à copier (tout sauf la clé source et les colonnes exclues)
    -----------------------------------------------------------------
    SELECT string_agg(format('%I', column_name), ', ')
    INTO   v_src_cols
    FROM   information_schema.columns
    WHERE  table_schema = p_src_schema
      AND  table_name   = p_src_table
      AND  column_name <> p_key_col               -- on ne copie pas la clé directement
      AND  column_name <> ALL (p_excl_cols);      -- colonnes optionnelles à ignorer

    -----------------------------------------------------------------
    -- 2️⃣ Clause SET pour l’UPDATE
    --    - on exclut la colonne cible qui reçoit la clé (p_target_key)
    --    - on exclut toute colonne d’identité du tableau cible
    --    - on exclut la colonne « modifie » (valeur fixe)
    -----------------------------------------------------------------
    SELECT string_agg(
               format('%I = EXCLUDED.%I', column_name, column_name),
               ', '
           )
    INTO   v_set_clause
    FROM   information_schema.columns
    WHERE  table_schema = p_tgt_schema
      AND  table_name   = p_tgt_table
      AND  column_name <> p_target_key          -- id_prod (clé de conflit)
      AND  column_name <> 'modifie'             -- valeur fixe
      AND  column_name NOT IN (                 -- exclure les colonnes d’identité
            SELECT column_name
            FROM   information_schema.columns
            WHERE  table_schema = p_tgt_schema
              AND  table_name   = p_tgt_table
              AND  is_identity = 'YES'
          )
      AND  column_name <> ALL (p_excl_cols);

    -----------------------------------------------------------------
    -- 3️⃣ Construction de la requête dynamique
    -----------------------------------------------------------------
    v_sql := format(
        $f$
        INSERT INTO %I.%I (               -- colonnes cibles
            %I,               -- id_prod (receveur de la clé source)
            %s,               -- autres colonnes à copier
            modifie           -- colonne fixe
        )
        SELECT
            %I AS %I,          -- id_cana → id_prod
            %s,                -- autres colonnes source
            'CREATED'::mlrnom.modifie    -- valeur fixe
        FROM %I.%I
        ON CONFLICT (%I) DO UPDATE          -- id_prod = clé de conflit
        SET                            -- mise à jour des colonnes copiées
            modifie = EXCLUDED.modifie;    -- toujours 'CREATED'
        $f$,
        p_tgt_schema, p_tgt_table,                     -- cible
        p_target_key,                                   -- première colonne cible (id_prod)
        v_src_cols,                                     -- autres colonnes cibles
        p_key_col, p_target_key,                        -- SELECT : id_cana → id_prod
        v_src_cols,                                     -- autres colonnes source
        p_src_schema, p_src_table,                     -- source
        p_target_key,                                   -- clause ON CONFLICT (id_prod)
        v_set_clause                                    -- clause UPDATE
    );

    -----------------------------------------------------------------
    -- 4️⃣ Exécution
    -----------------------------------------------------------------
    EXECUTE v_sql;
END;
$$;

-- --------------------------------------------------------------
--  Truncate every table whose name ends with "_modification"
-- --------------------------------------------------------------
DO
$$
DECLARE
    r   RECORD;
    sql TEXT := '';
BEGIN
    ------------------------------------------------------------------
    -- 1️⃣  Gather the qualified table names
    ------------------------------------------------------------------
    FOR r IN
        SELECT
            quote_ident(schemaname) AS schema_name,
            quote_ident(tablename)   AS table_name
        FROM pg_tables
        WHERE tablename LIKE '%\_modification' ESCAPE '\'
          -- optional: limit to a specific schema, e.g. 'public'
          -- AND schemaname = 'public'
    LOOP
        -- Build a comma‑separated list of tables to truncate
        sql := sql || format('%I.%I, ', r.schema_name, r.table_name);
    END LOOP;

    ------------------------------------------------------------------
    -- 2️⃣  If we found any tables, execute the TRUNCATE statement
    ------------------------------------------------------------------
    IF sql <> '' THEN
        -- remove the trailing comma+space
        sql := left(sql, -2);

        -- Add CASCADE if you want to automatically truncate dependent tables
        sql := 'TRUNCATE ' || sql || ' RESTART IDENTITY CASCADE;';

        RAISE NOTICE 'Executing: %', sql;   -- shows the command in the log
        EXECUTE sql;
    ELSE
        RAISE NOTICE 'No tables ending with "_modification" were found.';
    END IF;
END;
$$;

-- --------------------------------------------------------------
--  Truncate every table whose is "anomalie"
-- --------------------------------------------------------------
DO
$$
DECLARE
    r   RECORD;
    sql TEXT := '';
BEGIN
    ------------------------------------------------------------------
    -- 1️⃣  Gather the qualified table names
    ------------------------------------------------------------------
    FOR r IN
        SELECT
            quote_ident(schemaname) AS schema_name,
            quote_ident(tablename)   AS table_name
        FROM pg_tables
        WHERE tablename LIKE '%\anomalie' ESCAPE '\'
          -- optional: limit to a specific schema, e.g. 'public'
          -- AND schemaname = 'public'
    LOOP
        -- Build a comma‑separated list of tables to truncate
        sql := sql || format('%I.%I, ', r.schema_name, r.table_name);
    END LOOP;

    ------------------------------------------------------------------
    -- 2️⃣  If we found any tables, execute the TRUNCATE statement
    ------------------------------------------------------------------
    IF sql <> '' THEN
        -- remove the trailing comma+space
        sql := left(sql, -2);

        -- Add CASCADE if you want to automatically truncate dependent tables
        sql := 'TRUNCATE ' || sql || ' RESTART IDENTITY CASCADE;';

        RAISE NOTICE 'Executing: %', sql;   -- shows the command in the log
        EXECUTE sql;
    ELSE
        RAISE NOTICE 'No tables ending with "anomalie" were found.';
    END IF;
END;
$$;






SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'cana',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'cana_modification',
    p_key_col     => 'id_cana',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
     -- exemples de colonnes à ignorer
);
    
SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'taric',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'taric_modification',
    p_key_col     => 'id_taric',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

    
SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'formulaire',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'formulaire_modification',
    p_key_col     => 'id_formulaire',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

    
SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'taxe',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'taxe_modification',
    p_key_col     => 'id_taxe',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

    
SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'n_region',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'n_region_modification',
    p_key_col     => 'id_region',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);


    
SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'groupe_produit',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'groupe_produit_modification',
    p_key_col     => 'id_groupe_produit',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);


SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'tarif_regionalise',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'tarif_regionalise_modification',
    p_key_col     => 'id_tarif_regionalise',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'taric_cana',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'taric_cana_modification',
    p_key_col     => 'id_taric_cana',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'taric_cana_taxe_tarif',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'taric_cana_taxe_tarif_modification',
    p_key_col     => 'id_technique',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);

SELECT copy_to_modification(
    p_src_schema  => 'mlrnom',
    p_src_table   => 'acces_formulaire',
    p_tgt_schema  => 'mlrnom',
    p_tgt_table   => 'acces_formulaire_modification',
    p_key_col     => 'id_technique',   -- colonne d’identité source
    p_target_key  => 'id_prod'   -- colonne cible où copier la clé
);



--- ALTER TABLE mlrnom.acces_formulaire_modification DROP COLUMN id_prod;
--- ALTER TABLE mlrnom.taric_cana_taxe_tarif_modification DROP COLUMN id_prod;
ALTER TABLE mlrnom.acces_formulaire DROP COLUMN id_technique;
ALTER TABLE mlrnom.taric_cana_taxe_tarif DROP COLUMN id_technique;
commit;

ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification DROP CONSTRAINT IF EXISTS acces_formulaire_modification_id_taric_cana_id_prod_fkey;
commit;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification
    ADD CONSTRAINT acces_formulaire_modification_id_taric_cana_fkey FOREIGN KEY (id_taric_cana)
    REFERENCES mlrnom.taric_cana_modification (id_taric_cana) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
commit;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification DROP CONSTRAINT IF EXISTS acces_formulaire_modification_id_formulaire_id_prod_fkey;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification
    ADD CONSTRAINT acces_formulaire_modification_id_formulaire_fkey FOREIGN KEY (id_formulaire)
    REFERENCES mlrnom.formulaire_modification (id_formulaire) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

commit;

ALTER TABLE IF EXISTS mlrnom.taric_cana_modification DROP CONSTRAINT IF EXISTS taric_cana_modification_id_cana_id_prod_fkey;

ALTER TABLE IF EXISTS mlrnom.taric_cana_modification
    ADD CONSTRAINT taric_cana_modification_id_cana_fkey FOREIGN KEY (id_cana)
    REFERENCES mlrnom.cana_modification (id_cana) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS mlrnom.taric_cana_modification DROP CONSTRAINT IF EXISTS taric_cana_modification_id_groupe_produit_id_prod_fkey;

ALTER TABLE IF EXISTS mlrnom.taric_cana_modification
    ADD CONSTRAINT taric_cana_modification_id_groupe_produit_fkey FOREIGN KEY (id_groupe_produit)
    REFERENCES mlrnom.groupe_produit_modification (id_groupe_produit) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS mlrnom.taric_cana_modification DROP CONSTRAINT IF EXISTS taric_cana_modification_id_taric_id_prod_fkey;
commit;
update mlrnom.taric_cana_modification tcm set 
    id_taric=(select id_taric from mlrnom.taric_modification tm where tm.id_prod = tcm.id_taric),
    id_cana=(select id_cana from mlrnom.cana_modification cm where cm.id_prod = tcm.id_cana),
    id_groupe_produit=(select id_groupe_produit from mlrnom.groupe_produit_modification gm where gm.id_prod = tcm.id_groupe_produit);

commit;
ALTER TABLE IF EXISTS mlrnom.taric_cana_modification
    ADD CONSTRAINT taric_cana_modification_id_taric_fkey FOREIGN KEY (id_taric)
    REFERENCES mlrnom.taric_modification (id_taric) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;



update mlrnom.tarif_regionalise_modification tr set id_region=(select id_region from mlrnom.n_region_modification nr where tr.id_region = nr.id_prod);
commit;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification DROP CONSTRAINT IF EXISTS acces_formulaire_modification_id_formulaire_fkey;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification DROP CONSTRAINT IF EXISTS acces_formulaire_modification_id_taric_cana_fkey;
ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification DROP CONSTRAINT IF EXISTS acces_formulaire_modification_pkey;
commit;
update mlrnom.acces_formulaire_modification afm set id_taric_cana=(select id_taric_cana from mlrnom.taric_cana_modification tcm where afm.id_taric_cana = tcm.id_prod),id_formulaire=(select id_formulaire from mlrnom.formulaire_modification fm where afm.id_formulaire = fm.id_prod) ;
commit;

ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification
    ADD CONSTRAINT acces_formulaire_modification_pkey PRIMARY KEY (id_taric_cana, id_formulaire);

ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification
    ADD CONSTRAINT acces_formulaire_modification_id_formulaire_fkey FOREIGN KEY (id_formulaire)
    REFERENCES mlrnom.formulaire_modification (id_formulaire) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS mlrnom.acces_formulaire_modification
    ADD CONSTRAINT acces_formulaire_modification_id_taric_cana_fkey FOREIGN KEY (id_taric_cana)
    REFERENCES mlrnom.taric_cana_modification (id_taric_cana) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;



ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification DROP CONSTRAINT IF EXISTS taric_cana_taxe_tarif_modification_id_taric_cana_id_prod_fkey;
ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification DROP CONSTRAINT IF EXISTS taric_cana_taxe_tarif_modification_id_taxe_id_prod_fkey;
ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification DROP CONSTRAINT IF EXISTS taric_cana_taxe_tarif_modification_pkey;
commit;

update mlrnom.taric_cana_taxe_tarif_modification tcttm 
set id_taric_cana=(select id_taric_cana from mlrnom.taric_cana_modification 
                   tcm where tcttm.id_taric_cana = tcm.id_prod),id_taxe=(select id_taxe from mlrnom.taxe_modification txm where txm.id_prod = tcttm.id_taxe);


ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification
    ADD CONSTRAINT taric_cana_taxe_tarif_modification_id_taric_cana_prod_fkey FOREIGN KEY (id_taric_cana)
    REFERENCES mlrnom.taric_cana_modification (id_taric_cana) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;


ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification
    ADD CONSTRAINT taric_cana_taxe_tarif_modification_id_taxe_fkey FOREIGN KEY (id_taxe)
    REFERENCES mlrnom.taxe_modification (id_taxe) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;


ALTER TABLE IF EXISTS mlrnom.taric_cana_taxe_tarif_modification
    ADD CONSTRAINT taric_cana_taxe_tarif_modification_pkey PRIMARY KEY (id_taric_cana, id_taxe);

commit;
