  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "PKG_BRAZIL_SYSTAX_SETUP" as
    pv_err_msg   VARCHAR2(4000);
    pv_backtrace VARCHAR2(4000);

    PROCEDURE sp_createindexes_cofinscest (deleteonly NUMBER) IS
    -----------------------------------------------------------------------------------------------------
    -- DESCRIPTION:  Executes sql statements for creating indices on TownshipUSPS
    --
    -- REVISION HISTORY:
    --
    -- DATE                WHO                COMMENTS
    -- ----------------------------------------------------------------------------------------------------
    -- 2011-05-20          CNG                Created
    -------------------------------------------------------------------------------------------------------

        process_error EXCEPTION;

        proc_name     CONSTANT VARCHAR2(60) := 'SP_CREATEINDEXES_COFINSCEST';

        proc_step     VARCHAR2(100);

        c1            BINARY_INTEGER;

        errmsg        VARCHAR2(1000);

        index1        VARCHAR2(400);
        index2        VARCHAR2(400);
        index3        VARCHAR2(400);
        index4        VARCHAR2(400);
        index5        VARCHAR2(400);
        index6        VARCHAR2(400);
        index7        VARCHAR2(400);
        index8        VARCHAR2(400);
        index9        VARCHAR2(400);
        index10       VARCHAR2(400);

        drop1         VARCHAR2(400);
        drop2         VARCHAR2(400);
        drop3         VARCHAR2(400);
        drop4         VARCHAR2(400);
        drop5         VARCHAR2(400);
        drop6         VARCHAR2(400);
        drop7         VARCHAR2(400);
        drop8         VARCHAR2(400);
        drop9         VARCHAR2(400);
        drop10        VARCHAR2(400);

        exists_ind    NUMBER(1);
        v_systaxcount NUMBER;
        v_exportid    NUMBER;
    BEGIN
     /*****************************************************************/
     /************                                       **************/
     /************     INITIALIZATION AND SETUP STEPS    **************/
     /************                                       **************/
     /*****************************************************************/

        fn_insert_message (proc_name || ' Indexes Started ');
        COMMIT;

        proc_step := 'DROP IDX_BRCOFINSRATE_COFINSCEST';

        drop4 := 'DROP INDEX IDX_BRCOFINSRATE_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRCOFINSRATE_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop4, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFDESTINO_COFINSCEST';

        drop5 := 'DROP INDEX IDX_BRUFDESTINO_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFDESTINO_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFORIGEM_COFINSCEST';

        drop6 := 'DROP INDEX IDX_BRUFORIGEM_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFORIGEM_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_MATNCM_COFINSCEST';

        drop7 := 'DROP INDEX IDX_MATNCM_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATNCM_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_DESTINACAO_COFINSCEST';

        drop8 := 'DROP INDEX IDX_DESTINACAO_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_DESTINACAO_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_MATORIGEM_COFINSCEST';

        drop9 := 'DROP INDEX IDX_MATORIGEM_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATORIGEM_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_ORIGEM_COFINSCEST';

        drop10 := 'DROP INDEX IDX_ORIGEM_COFINSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_ORIGEM_COFINSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        IF (deleteonly = 0) THEN
            proc_step := 'CREATE INDEX4';

            index4 := 'CREATE BITMAP INDEX idx_brcofinsrate_COFINSCEST ON COFINSPackageCEST (cofins_aliq ASC, cofins_cst ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index4, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX5';

            index5 := 'CREATE INDEX idx_brufdestino_COFINSCEST ON COFINSPackageCEST (uf_destino ASC) ' ||
                       ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX6';

            index6 := 'CREATE INDEX idx_bruforigem_COFINSCEST ON COFINSPackageCEST (uf_origem ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX7';

            index7 := 'CREATE BITMAP INDEX IDX_DESTINACAO_COFINSCEST ON COFINSPackageCEST (DESTINACAO ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX8';

            index8 := 'CREATE BITMAP INDEX IDX_MATORIGEM_COFINSCEST ON COFINSPackageCEST (MAT_ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX9';

            index9 := 'CREATE BITMAP INDEX IDX_ORIGEM_COFINSCEST ON COFINSPackageCEST (ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX10';

            index10 := 'CREATE INDEX IDX_MATNCM_COFINSCEST ON COFINSPackageCEST (MAT_NCM ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            fn_insert_message (proc_name || ' Indexes Created ');
            COMMIT;
        END IF;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;

            errmsg := substr(sqlerrm,1,255);

             -- Record Error in process messages
            fn_insert_message (proc_name || ' ' || proc_step || ' ' || errmsg);
            COMMIT;

            raise_application_error(-20001, errmsg);
    END sp_createindexes_cofinscest;

    PROCEDURE sp_createindexes_icmscest (deleteonly NUMBER) IS
    -----------------------------------------------------------------------------------------------------
    -- DESCRIPTION:  Executes sql statements for creating indices on TownshipUSPS
    --
    -- REVISION HISTORY:
    --
    -- DATE                WHO                COMMENTS
    -- ----------------------------------------------------------------------------------------------------
    -- 2011-05-20          CNG                Created
    -------------------------------------------------------------------------------------------------------

        process_error EXCEPTION;

        c1            BINARY_INTEGER;

        errmsg        VARCHAR2(1000);
        index1        VARCHAR2(400);
        index2        VARCHAR2(400);
        index3        VARCHAR2(400);
        index4        VARCHAR2(400);
        index5        VARCHAR2(400);
        index6        VARCHAR2(400);
        index7        VARCHAR2(400);
        index8        VARCHAR2(400);
        index9        VARCHAR2(400);
        --INDEX10     VARCHAR2(400);
        --INDEX11     VARCHAR2(400);
        --INDEX12     VARCHAR2(400);

        drop1         VARCHAR2(400);
        drop2         VARCHAR2(400);
        drop3         VARCHAR2(400);
        drop4         VARCHAR2(400);
        drop5         VARCHAR2(400);
        drop6         VARCHAR2(400);
        drop7         VARCHAR2(400);
        drop8         VARCHAR2(400);
        drop9         VARCHAR2(400);
        --DROP10      VARCHAR2(400);
        --DROP11      VARCHAR2(400);
        --DROP12      VARCHAR2(400);

        proc_name     CONSTANT VARCHAR2(60) := 'SP_CREATEINDEXES_ICMSCEST';
        proc_step     VARCHAR2(100);

        exists_ind    NUMBER(1);
        v_systaxcount NUMBER;
        v_exportid    NUMBER;
    BEGIN
     /*****************************************************************/
     /************                                       **************/
     /************     INITIALIZATION AND SETUP STEPS    **************/
     /************                                       **************/
     /*****************************************************************/

        fn_insert_message (proc_name || ' Indexes Started');
        COMMIT;

        proc_step := 'DROP IDX_BRICMSRATE_ICMSCEST';

        drop1 := 'DROP INDEX IDX_BRICMSRATE_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRICMSRATE_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop1, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFDESTINO_ICMSCEST';

        drop2 := 'DROP INDEX IDX_BRUFDESTINO_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFDESTINO_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop2, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFORIGEM_ICMSCEST';

        drop3 := 'DROP INDEX IDX_BRUFORIGEM_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFORIGEM_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop3, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_DESTINACAO_ICMSCEST';

        drop4 := 'DROP INDEX IDX_DESTINACAO_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_DESTINACAO_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop4, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_MATORIGEM_ICMSCEST';

        drop5 := 'DROP INDEX IDX_MATORIGEM_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATORIGEM_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_ORIGEM_ICMSCEST';

        drop6 := 'DROP INDEX IDX_ORIGEM_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_ORIGEM_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_MATNCM_ICMSCEST';

        drop7 := 'DROP INDEX IDX_MATNCM_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATNCM_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_CNAE_ICMSCEST';
        drop8 := 'DROP INDEX IDX_CNAE_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_CNAE_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        drop9 := 'DROP INDEX IDX_GENE_ICMSCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_GENE_ICMSCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP INDEX COMPLETED';

        IF (deleteonly = 0) THEN
            proc_step := 'CREATE INDEX1';

            index1 := 'CREATE BITMAP INDEX idx_bricmsrate_ICMSCEST ON ICMSPackageCEST   (icms_aliq ASC, icms_cst ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index1, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX2';

            index2 := 'CREATE INDEX idx_brufdestino_ICMSCEST ON ICMSPackageCEST (uf_destino ASC) ' ||
                       ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index2, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX3';

            index3:= 'CREATE INDEX idx_bruforigem_ICMSCEST ON ICMSPackageCEST (uf_origem ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index3, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX4';

            index4 := 'CREATE BITMAP INDEX IDX_DESTINACAO_ICMSCEST ON ICMSPackageCEST (DESTINACAO ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index4, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX5';

            index5 := 'CREATE BITMAP INDEX IDX_MATORIGEM_ICMSCEST ON ICMSPackageCEST (MAT_ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX6';

            index6:= 'CREATE BITMAP INDEX IDX_ORIGEM_ICMSCEST ON ICMSPackageCEST (ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX7';

            index7 := 'CREATE INDEX IDX_MATNCM_ICMSCEST ON ICMSPackageCEST (MAT_NCM ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX8';
            index8:= 'CREATE INDEX IDX_CNAE_ICMSCEST ON ICMSPackageCEST (CNAE ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX9';
            index9 := 'CREATE INDEX IDX_GENE_ICMSCEST ON ICMSPackageCEST (ICMS_GENE ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            fn_insert_message (proc_name || ' Indexes Created');
            COMMIT;
        END IF;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;

            errmsg := substr(sqlerrm,1,255);

            fn_insert_message (proc_name || ' ' || proc_step || ' ' || errmsg);
            COMMIT;

            raise_application_error(-20001,errmsg);
    END sp_createindexes_icmscest;

    PROCEDURE sp_createindexes_ipicest (deleteonly NUMBER) IS
    -----------------------------------------------------------------------------------------------------
    -- DESCRIPTION:  Executes sql statements for creating indices on TownshipUSPS
    --
    -- REVISION HISTORY:
    --
    -- DATE                WHO                COMMENTS
    -- ----------------------------------------------------------------------------------------------------
    -- 2011-05-20          CNG                Created
    -------------------------------------------------------------------------------------------------------

        process_error EXCEPTION;

        c1            BINARY_INTEGER;

        errmsg        VARCHAR2(1000);
        index1        VARCHAR2(400);
        index2        VARCHAR2(400);
        index3        VARCHAR2(400);
        index4        VARCHAR2(400);
        index5        VARCHAR2(400);
        index6        VARCHAR2(400);
        index7        VARCHAR2(400);
        index8        VARCHAR2(400);
        index9        VARCHAR2(400);
        index10       VARCHAR2(400);

        drop1         VARCHAR2(400);
        drop2         VARCHAR2(400);
        drop3         VARCHAR2(400);
        drop4         VARCHAR2(400);
        drop5         VARCHAR2(400);
        drop6         VARCHAR2(400);
        drop7         VARCHAR2(400);
        drop8         VARCHAR2(400);
        drop9         VARCHAR2(400);
        drop10        VARCHAR2(400);

        proc_name     CONSTANT VARCHAR2(60) := 'SP_CREATEINDEXES_IPICEST';
        proc_step     VARCHAR2(100);

        exists_ind    NUMBER(1);
        v_systaxcount NUMBER;
        v_exportid    NUMBER;
    BEGIN
     /*****************************************************************/
     /************                                       **************/
     /************     INITIALIZATION AND SETUP STEPS    **************/
     /************                                       **************/
     /*****************************************************************/

        fn_insert_message (proc_name || ' Indexes Started');
        COMMIT;

        proc_step := 'DROP IDX_BRIPIRATE_IPICEST';

        drop2 := 'DROP INDEX IDX_BRIPIRATE_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRIPIRATE_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop2, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFDESTINO_IPICEST';

        drop5 := 'DROP INDEX IDX_BRUFDESTINO_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFDESTINO_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFORIGEM_IPICEST';

        drop6 := 'DROP INDEX IDX_BRUFORIGEM_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFORIGEM_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_MATNCM_IPICEST';

        drop7 := 'DROP INDEX IDX_MATNCM_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATNCM_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_DESTINACAO_IPICEST';

        drop8 := 'DROP INDEX IDX_DESTINACAO_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_DESTINACAO_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_MATORIGEM_IPICEST';

        drop9 := 'DROP INDEX IDX_MATORIGEM_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATORIGEM_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_ORIGEM_IPICEST';

        drop10 := 'DROP INDEX IDX_ORIGEM_IPICEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_ORIGEM_IPICEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        IF (deleteonly = 0) THEN
            proc_step := 'CREATE INDEX2';

            index2 := 'CREATE BITMAP INDEX idx_bripirate_IPICEST ON IPIPackageCEST (ipi_aliq ASC, ipi_cst ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index2, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);


            proc_step := 'CREATE INDEX5';

            index5 := 'CREATE INDEX idx_brufdestino_IPICEST ON IPIPackageCEST (uf_destino ASC) ' ||
                       ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX6';

            index6 := 'CREATE INDEX idx_bruforigem_IPICEST ON IPIPackageCEST (uf_origem ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX7';

            index7 := 'CREATE BITMAP INDEX IDX_DESTINACAO_IPICEST ON IPIPackageCEST (DESTINACAO ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX8';

            index8 := 'CREATE BITMAP INDEX IDX_MATORIGEM_IPICEST ON IPIPackageCEST (MAT_ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX9';

            index9 := 'CREATE BITMAP INDEX IDX_ORIGEM_IPICEST ON IPIPackageCEST (ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX10';

            index10 := 'CREATE INDEX IDX_MATNCM_IPICEST ON IPIPackageCEST (MAT_NCM ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            fn_insert_message (proc_name || ' Indexes Created');
            COMMIT;
         END IF;

         COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;

            errmsg := substr(sqlerrm,1,255);

            fn_insert_message (proc_name || ' ' || proc_step || ' ' || errmsg);
            COMMIT;

            raise_application_error(-20001, errmsg);
    END sp_createindexes_ipicest;

    PROCEDURE sp_createindexes_piscest (deleteonly NUMBER) IS
    -----------------------------------------------------------------------------------------------------
    -- DESCRIPTION:  Executes sql statements for creating indices on TownshipUSPS
    --
    -- REVISION HISTORY:
    --
    -- DATE                WHO                COMMENTS
    -- ----------------------------------------------------------------------------------------------------
    -- 2011-05-20          CNG                Created
    -------------------------------------------------------------------------------------------------------

        process_error EXCEPTION;

        c1            BINARY_INTEGER;

        errmsg        VARCHAR2(1000);
        index1        VARCHAR2(400);
        index2        VARCHAR2(400);
        index3        VARCHAR2(400);
        index4        VARCHAR2(400);
        index5        VARCHAR2(400);
        index6        VARCHAR2(400);
        index7        VARCHAR2(400);
        index8        VARCHAR2(400);
        index9        VARCHAR2(400);
        index10       VARCHAR2(400);

        drop1         VARCHAR2(400);
        drop2         VARCHAR2(400);
        drop3         VARCHAR2(400);
        drop4         VARCHAR2(400);
        drop5         VARCHAR2(400);
        drop6         VARCHAR2(400);
        drop7         VARCHAR2(400);
        drop8         VARCHAR2(400);
        drop9         VARCHAR2(400);
        drop10        VARCHAR2(400);

        proc_name     CONSTANT VARCHAR2(60) := 'SP_CREATEINDEXES_PISCEST';
        proc_step     VARCHAR2(100);

        exists_ind    NUMBER(1);
        v_systaxcount NUMBER;
        v_exportid    NUMBER;
    BEGIN
     /*****************************************************************/
     /************                                       **************/
     /************     INITIALIZATION AND SETUP STEPS    **************/
     /************                                       **************/
     /*****************************************************************/

        fn_insert_message (proc_name || ' Indexes Started');
        COMMIT;

        proc_step := 'DROP IDX_BRPISRATE_PISCEST';

        drop3 := 'DROP INDEX IDX_BRPISRATE_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRPISRATE_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop3, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFDESTINO_PISCEST';

        drop5 := 'DROP INDEX IDX_BRUFDESTINO_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFDESTINO_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_BRUFORIGEM_PISCEST';

        drop6 := 'DROP INDEX IDX_BRUFORIGEM_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_BRUFORIGEM_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP IDX_MATNCM_PISCEST';

        drop7 := 'DROP INDEX IDX_MATNCM_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATNCM_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_DESTINACAO_PISCEST';

        drop8 := 'DROP INDEX IDX_DESTINACAO_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_DESTINACAO_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_MATORIGEM_PISCEST';

        drop9 := 'DROP INDEX IDX_MATORIGEM_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_MATORIGEM_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'IDX_ORIGEM_PISCEST';

        drop10 := 'DROP INDEX IDX_ORIGEM_PISCEST';

        SELECT
            COUNT(*)
        INTO
            exists_ind
        FROM
            user_indexes
        WHERE
            UPPER(index_name) = 'IDX_ORIGEM_PISCEST';

        IF (exists_ind > 0) THEN
            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, drop10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);
        END IF;

        proc_step := 'DROP INDEX COMPLETED';

        IF (deleteonly = 0) THEN
            proc_step := 'CREATE INDEX3';

            index3 := 'CREATE BITMAP INDEX idx_brpisrate_PISCEST ON PISPackageCEST (pis_aliq ASC, pis_cst ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index3, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX5';

            index5 := 'CREATE INDEX idx_brufdestino_PISCEST ON PISPackageCEST (uf_destino ASC) ' ||
                       ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index5, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX6';

            index6 := 'CREATE INDEX idx_bruforigem_PISCEST ON PISPackageCEST (uf_origem ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index6, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX7';

            index7 := 'CREATE BITMAP INDEX IDX_DESTINACAO_PISCEST ON PISPackageCEST (DESTINACAO ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index7, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX8';

            index8 := 'CREATE BITMAP INDEX IDX_MATORIGEM_PISCEST ON PISPackageCEST (MAT_ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index8, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX9';

            index9 := 'CREATE BITMAP INDEX IDX_ORIGEM_PISCEST ON PISPackageCEST (ORIGEM ASC) ' ||
                      ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index9, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            proc_step := 'CREATE INDEX10';

            index10 := 'CREATE INDEX IDX_MATNCM_PISCEST ON PISPackageCEST (MAT_NCM ASC) ' ||
                          ' PCTFREE 5 NOLOGGING INITRANS 2 MAXTRANS 255 TABLESPACE dmcdi_index '||
                            ' STORAGE ( INITIAL 235995136 NEXT 20480000 PCTINCREASE 0 MINEXTENTS 1 MAXEXTENTS 1000) ';

            c1 := dbms_sql.open_cursor;

            dbms_sql.parse(c1, index10, dbms_sql.NATIVE);
            dbms_sql.close_cursor(c1);

            fn_insert_message (proc_name || ' Indexes Created');
            COMMIT;
        END IF;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;

            errmsg := substr(sqlerrm,1,255);

            fn_insert_message (proc_name || ' ' || proc_step || ' ' || errmsg);
            COMMIT;

            raise_application_error(-20001,errmsg);
    END sp_createindexes_piscest;

    PROCEDURE sp_brazilsystaxsetuptables1 (in_runstats NUMBER) IS
    --
    -- To modify this template, edit file PROC.TXT in TEMPLATE
    -- directory of SQL Navigator
    --
    -- Purpose: Briefly explain the functionality of the procedure
    --
    -- MODIFICATION HISTORY
    -- Person      Date    Comments
    -- ---------   ------  -------------------------------------------

        errmsg               NVARCHAR2(1000);

        proc_name            CONSTANT VARCHAR2 (500) := 'SP_BRAZILSYSTAXRULSETUPTABLES1';
        proc_step            VARCHAR2(100);

        v_matorigemcount     NUMBER(9);
        v_exportid           NUMBER;
        v_systaxcount        NUMBER;
        v_tablecount         NUMBER;
        v_maxpackagetotal    NUMBER;
        v_maxpackageicms     NUMBER;
        v_maxpackageipi      NUMBER;
        v_maxpackagepis      NUMBER;
        v_maxpackagecofins   NUMBER;

        invalidpackagetotal EXCEPTION;
        -- Declare program variables as shown above
    BEGIN
        fn_insert_message (proc_name || ' started');
        COMMIT;

        UPDATE brazilprocesslog SET
            status = 0,
            errormsg = NULL
        WHERE
            procname = 'SP_BRAZILSYSTAXSETUPTABLES1';

        COMMIT;

        /*Raj Moved this to his process of after loading the Brazil content for the regular monthly update*/
        IF (in_runstats = 1) THEN
            fn_insert_message (proc_name || ' Started BrazilSystaxRules Statistics');
            COMMIT;

            dbms_stats.gather_table_stats('BRAZILPROD259','BRAZILSYSTAXRULES');

            fn_insert_message (proc_name || ' Completed BrazilSystaxRules Statistics');
            COMMIT;
        END IF;

        --fn_insert_message (proc_name || ' Drop Base Table Indexes');
        sp_createindexes_ipicest(1);

        sp_createindexes_piscest(1);

        sp_createindexes_cofinscest(1);

        sp_createindexes_icmscest(1);

        EXECUTE IMMEDIATE 'truncate table brazilsystaxipicest_stage';
        EXECUTE IMMEDIATE 'truncate table brazilsystaxpiscest_stage';
        EXECUTE IMMEDIATE 'truncate table brazilsystaxcofinscest_stage';
        EXECUTE IMMEDIATE 'truncate table brazilsystaxicmscest_stage';

        fn_insert_message (proc_name || ' IPI CEST LOAD');
        COMMIT;

        --IPI CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT  /*+APPEND*/ INTO brazilsystaxipicest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            ipi_cst,
            ipi_vig_de,
            ipi_vig_ate,
            ent_sai,
            ipi_aliq,
            ipi_p_red_bc,
            ipi_cenq,
            ipi_bc_comp,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate,
            IPI_INF_ADIC
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            NULL AS cest_desc, -- tgt.cest_desc,
            ipi_cst,
            ipi_vig_de,
            ipi_vig_ate,
            ent_sai,
            ipi_aliq,
            ipi_p_red_bc,
            ipi_cenq,
            ipi_bc_comp,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                           AS packagetotal,
            LPAD(mat_ncm, 8, '0')
                || NVL2(mat_ex_tipi, LPAD(mat_ex_tipi, 2, '0'), NULL)
                || NVL2(cest, LPAD(cest, 7, '0'), NULL) AS fullncm,
            NULL                                        AS commcodecategoryid,
            NULL                                        AS cceffdate,
            IPI_INF_ADIC
        FROM
            brazilsystaxrules;

        COMMIT;

        fn_insert_message (proc_name || ' PIS CEST LOAD');
        COMMIT;

        --PIS CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT /*+APPEND*/ INTO brazilsystaxpiscest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            pis_cst,
            pis_vig_de,
            pis_vig_ate,
            ent_sai,
            pis_aliq,
            pis_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            NULL                                      AS cest_desc,  --tgt.cest_desc,
            pis_cst,
            pis_vig_de,
            pis_vig_ate,
            ent_sai,
            pis_aliq,
            pis_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                         AS packagetotal,
            lpad(mat_ncm, 8, '0')
              || nvl2(mat_ex_tipi, lpad(mat_ex_tipi, 2, '0'), NULL)
              || nvl2(cest, lpad(cest, 7, '0'), NULL) AS fullncm,
            NULL                                      AS commcodecategoryid,
            NULL                                      AS cceffdate
        FROM
            brazilsystaxrules;

        COMMIT;

        fn_insert_message (proc_name || ' COFINS CEST LOAD');
        COMMIT;

        --COFINS CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT /*+APPEND*/ INTO brazilsystaxcofinscest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            cofins_cst,
            cofins_vig_de,
            cofins_vig_ate,
            ent_sai,
            cofins_aliq,
            cofins_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            NULL                                      AS cest_desc,
            cofins_cst,
            cofins_vig_de,
            cofins_vig_ate,
            ent_sai,
            cofins_aliq,
            cofins_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                         AS packagetotal,
            lpad(mat_ncm, 8, '0')
              || nvl2(mat_ex_tipi, lpad(mat_ex_tipi, 2, '0'), NULL)
              || nvl2(cest, lpad(cest, 7, '0'), NULL) AS fullncm,
            NULL                                      AS commcodecategoryid,
            NULL                                      AS cceffdate
        FROM
            brazilsystaxrules;

        COMMIT;

        fn_insert_message (proc_name || ' ICMS CEST LOAD');
        COMMIT;

        INSERT /*+APPEND*/ INTO brazilsystaxicmscest_stage
        (
            uf_origem,
            uf_destino,
            ipi_aliq,
            icms_aliq,
            icms_fcp,
            icms_st_aliq,
            icms_st_fcp,
            icms_p_dif,
            icms_ant_aliq,
            icms_ant_fcp,
            icms_st_mva,
            icms_st_mva_aj,
            icms_ant_mva,
            icms_ant_mva_aj,
            icms_ufdest_fcp,
            icms_ufdest_aliq_id,
            icms_ufdest_cst,
            icms_p_red_bc,
            icms_st_p_red_bc,
            icms_ant_p_redbc,
            icms_ufdest_p_red_bc,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            icms_vig_de,
            icms_vig_ate,
            icms_st_vig_de,
            icms_st_vig_ate,
            icms_ufdest_vig_de,
            icms_ufdest_vig_ate,
            icms_ant_vig_de,
            icms_ant_vig_ate,
            ent_sai,
            icms_cst,
            icms_aliq_deson,
            icms_ant_enc_tr,
            mun_orig,
            mun_dest,
            icms_bc_comp_fcp,
            icms_ant_bc_comp_fcp,
            icms_st_bc_comp_fcp,
            icms_ufdest_bc_comp_fcp,
            icms_mot_deson,
            icms_st_mva_pos,
            icms_st_mva_neg,
            icms_st_mva_neut,
            packagetotal,
            icms_st_perc_fx,
            icms_ant_perc_fx,
            cnae,
            fullncm,
            commcodecategoryid,
            cceffdate,
            icms_gene,
            icms_dif_aliq_nc,
            ICMS_INF_ADIC
            
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            ipi_aliq,
            icms_aliq,
            icms_fcp,
            icms_st_aliq,
            icms_st_fcp,
            icms_p_dif,
            icms_ant_aliq,
            icms_ant_fcp,
            icms_st_mva,
            icms_st_mva_aj,
            icms_ant_mva,
            icms_ant_mva_aj,
            icms_ufdest_fcp,
            icms_ufdest_aliq_id,
            icms_ufdest_cst,
            decode(icms_p_red_bc, 0, NULL, icms_p_red_bc)               AS icms_p_red_bc,
            decode(icms_st_p_red_bc, 0, NULL, icms_st_p_red_bc)         AS icms_st_p_red_bc,
            decode(icms_ant_p_redbc, 0, NULL, icms_ant_p_redbc)         AS icms_ant_p_redbc,
            decode(icms_ufdest_p_red_bc, 0, NULL, icms_ufdest_p_red_bc) AS icms_ufdest_p_red_bc,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            NULL                                                        AS cest_desc,
            icms_vig_de,
            icms_vig_ate,
            icms_st_vig_de,
            icms_st_vig_ate,
            icms_ufdest_vig_de,
            icms_ufdest_vig_ate,
            icms_ant_vig_de,
            icms_ant_vig_ate,
            ent_sai,
            icms_cst,
            icms_aliq_deson,
            icms_ant_enc_tr,
            mun_orig,
            mun_dest,
            icms_bc_comp_fcp,
            icms_ant_bc_comp_fcp,
            icms_st_bc_comp_fcp,
            icms_ufdest_bc_comp_fcp,
            icms_mot_deson,
            icms_st_mva_pos,
            icms_st_mva_neg,
            icms_st_mva_neut,
            2                                                           AS packagetotal,
            icms_st_perc_fx,
            icms_ant_perc_fx,
            NULL                                                        AS cnae,
            lpad(mat_ncm, 8, '0')
              || nvl2(mat_ex_tipi, lpad(mat_ex_tipi, 2, '0'), NULL)
              || nvl2(cest, lpad(cest, 7, '0'), NULL)                   AS fullncm,
            NULL                                                        AS commcodecategoryid,
            NULL                                                        AS cceffdate,
            CASE
                WHEN icms_gene LIKE '%cBenef=%' THEN
                    substr(icms_gene,(instr(icms_gene, 'cBenef=') + 7), 8)
                ELSE
                    NULL
            END                                                         AS icms_gene,
            icms_dif_aliq_nc,
            ICMS_INF_ADIC
        FROM
            brazilsystaxrules
        where cnae is null;

       fn_insert_message (proc_name || ' ICMS CEST CNAE LOAD');
        commit;
            --ICMS CEST
            insert /*+APPEND*/  into brazilsystaxicmscest_stage
            (
                uf_origem, uf_destino, ipi_aliq, icms_aliq, icms_fcp, icms_st_aliq, icms_st_fcp,
                icms_p_dif, icms_ant_aliq, icms_ant_fcp, icms_st_mva, icms_st_mva_aj,
                icms_ant_mva, icms_ant_mva_aj, icms_ufdest_fcp, icms_ufdest_aliq_id,
                icms_ufdest_cst,
                icms_p_red_bc,
                icms_st_p_red_bc,
                icms_ant_p_redbc,
                icms_ufdest_p_red_bc,
                origem, mat_origem, destinacao, cod_natop, mat_ncm, mat_ex_tipi, cest, CEST_DESC,
                icms_vig_de, icms_vig_ate, icms_st_vig_de, icms_st_vig_ate, icms_ufdest_vig_de,
                icms_ufdest_vig_ate, icms_ant_vig_de, icms_ant_vig_ate,
                ent_sai, icms_cst, icms_aliq_deson, icms_ant_enc_tr, mun_orig,
                mun_dest, icms_bc_comp_fcp, icms_ant_bc_comp_fcp, icms_st_bc_comp_fcp,
                icms_ufdest_bc_comp_fcp, icms_mot_deson, icms_st_mva_pos, icms_st_mva_neg, icms_st_mva_neut,
                PACKAGETOTAL, icms_st_perc_fx,
                icms_ant_perc_fx, cnae, FULLNCM,
                COMMCODECATEGORYID, CCEFFDATE,
                icms_gene,
                icms_dif_aliq_nc,
                ICMS_INF_ADIC
            )
            WITH DATA AS
            (select /*+ PARALLEL */ distinct uf_origem, uf_destino, ipi_aliq, icms_aliq, icms_fcp, icms_st_aliq, icms_st_fcp,
                icms_p_dif, icms_ant_aliq, icms_ant_fcp, icms_st_mva, icms_st_mva_aj,
                icms_ant_mva, icms_ant_mva_aj, icms_ufdest_fcp, icms_ufdest_aliq_id,
                icms_ufdest_cst,
                decode(icms_p_red_bc, 0, null, icms_p_red_bc) icms_p_red_bc,
                decode(icms_st_p_red_bc, 0, null, icms_st_p_red_bc) icms_st_p_red_bc,
                decode(icms_ant_p_redbc, 0, null, icms_ant_p_redbc) icms_ant_p_redbc,
                decode(icms_ufdest_p_red_bc, 0, null, icms_ufdest_p_red_bc) icms_ufdest_p_red_bc,
                origem, mat_origem, destinacao, cod_natop, br.mat_ncm, br.mat_ex_tipi, cest, NULL AS CEST_DESC,
                icms_vig_de, icms_vig_ate, icms_st_vig_de, icms_st_vig_ate, icms_ufdest_vig_de,
                icms_ufdest_vig_ate, icms_ant_vig_de, icms_ant_vig_ate,
                ent_sai, icms_cst, icms_aliq_deson, icms_ant_enc_tr, mun_orig,
                mun_dest, icms_bc_comp_fcp, icms_ant_bc_comp_fcp, icms_st_bc_comp_fcp,
                   icms_ufdest_bc_comp_fcp, icms_mot_deson, icms_st_mva_pos, icms_st_mva_neg, icms_st_mva_neut,
                    2 AS PACKAGETOTAL, icms_st_perc_fx,
                     icms_ant_perc_fx, cnae, LPAD (mat_ncm, 8, '0') || NVL2(mat_ex_tipi, LPAD (mat_ex_tipi, 2, '0'), null) || NVL2(cest, LPAD(cest, 7, '0'), null) AS FULLNCM,
                     NULL AS COMMCODECATEGORYID, NULL AS CCEFFDATE,
                     CASE WHEN ICMS_GENE like '%cBenef=%' then SUBSTR(icms_gene,(INSTR(icms_gene,'cBenef=')+7),8)
                    else null end icms_gene,
                    icms_dif_aliq_nc,ICMS_INF_ADIC
               from BRAZILSYSTAXRULES br)
                SELECT /*+ PARALLEL */ uf_origem, uf_destino, ipi_aliq, icms_aliq, icms_fcp, icms_st_aliq, icms_st_fcp,
                icms_p_dif, icms_ant_aliq, icms_ant_fcp, icms_st_mva, icms_st_mva_aj,
                icms_ant_mva, icms_ant_mva_aj, icms_ufdest_fcp, icms_ufdest_aliq_id,
                icms_ufdest_cst,
                icms_p_red_bc,
                icms_st_p_red_bc,
                icms_ant_p_redbc,
                icms_ufdest_p_red_bc,
                origem, mat_origem, destinacao, cod_natop, mat_ncm, mat_ex_tipi, cest, null cestdesc   ,
                icms_vig_de, icms_vig_ate, icms_st_vig_de, icms_st_vig_ate, icms_ufdest_vig_de,
                icms_ufdest_vig_ate, icms_ant_vig_de, icms_ant_vig_ate,
                ent_sai, icms_cst, icms_aliq_deson, icms_ant_enc_tr, mun_orig,
                mun_dest, icms_bc_comp_fcp, icms_ant_bc_comp_fcp, icms_st_bc_comp_fcp,
                icms_ufdest_bc_comp_fcp, icms_mot_deson, icms_st_mva_pos, icms_st_mva_neg, icms_st_mva_neut,
               2,ICMS_ST_PERC_FX,
              ICMS_ANT_PERC_FX,
              TRIM(COLUMN_VALUE) CNAE, LPAD (mat_ncm, 8, '0') || NVL2(mat_ex_tipi, LPAD (mat_ex_tipi, 2, '0'), null) || NVL2(cest, LPAD(cest, 7, '0'), null) fullncm,
              null, null, icms_gene,icms_dif_aliq_nc,ICMS_INF_ADIC
                  FROM DATA, XMLTABLE(('"' || REPLACE(CNAE, ',', '","') || '"'))
                      where cnae is not null;
                      
                      
                 fn_insert_message (proc_name || ' ICMS CEST PARENT LOAD');
        commit;
     insert /*+APPEND*/  into brazilsystaxicmscest_stage
     (
        uf_origem,
        uf_destino,
        ipi_aliq,
        icms_aliq,
        icms_fcp,
        icms_st_aliq,
        icms_st_fcp,
        icms_p_dif,
        icms_ant_aliq,
        icms_ant_fcp,
        icms_st_mva,
        icms_st_mva_aj,
        icms_ant_mva,
        icms_ant_mva_aj,
        icms_ufdest_fcp,
        icms_ufdest_aliq_id,
        icms_ufdest_cst,
        icms_p_red_bc,
        icms_st_p_red_bc,
        icms_ant_p_redbc,
        icms_ufdest_p_red_bc,
        origem,
        mat_origem,
        destinacao,
        cod_natop,
        mat_ncm,
        mat_ex_tipi,
        cest,
        cest_desc,
        icms_vig_de,
        icms_vig_ate,
        icms_st_vig_de,
        icms_st_vig_ate,
        icms_ufdest_vig_de,
        icms_ufdest_vig_ate,
        icms_ant_vig_de,
        icms_ant_vig_ate,
        ent_sai,
        icms_cst,
        icms_aliq_deson,
        icms_ant_enc_tr,
        mun_orig,
        mun_dest,
        icms_bc_comp_fcp,
        icms_ant_bc_comp_fcp,
        icms_st_bc_comp_fcp,
        icms_ufdest_bc_comp_fcp,
        icms_mot_deson,
        icms_st_mva_pos,
        icms_st_mva_neg,
        icms_st_mva_neut,
        packagetotal,
        icms_st_perc_fx,
        icms_ant_perc_fx,
        cnae,
        fullncm,
        commcodecategoryid,
        cceffdate,
        icms_gene,
        icms_dif_aliq_nc,
        ICMS_INF_ADIC
     )
            SELECT /*+ PARALLEL(8)*/ DISTINCT
            /*child.uf_origem orig_uf_origem,
            child.uf_destino orig_uf_destino,
            child.origem orig_origem,
            child.mat_origem orig_mat_origem,
            child.destinacao orig_destinacao,
            child.mat_ncm orig_mat_ncm,
            child.mat_ex_tipi orig_mat_ex_tipi,
            child.cest orig_cest,
            child.mun_dest orig_mun_dest,*/
            child.uf_origem,
            child.uf_destino,
            child.ipi_aliq,
            child.icms_aliq,
            child.icms_fcp,
            child.icms_st_aliq,
            child.icms_st_fcp,
            child.icms_p_dif,
            child.icms_ant_aliq,
            child.icms_ant_fcp,
            child.icms_st_mva,
            child.icms_st_mva_aj,
            child.icms_ant_mva,
            child.icms_ant_mva_aj,
            child.icms_ufdest_fcp,
            child.icms_ufdest_aliq_id,
            child.icms_ufdest_cst,
            child.icms_p_red_bc,
            child.icms_st_p_red_bc,
            child.icms_ant_p_redbc,
            child.icms_ufdest_p_red_bc,
            child.origem,
            child.mat_origem,
            child.destinacao,
            child.cod_natop,
            child.mat_ncm,
            cast(NULL as number(10)) mat_ex_tipi,
            cast(NULL as number(8)) cest,
            child.cest_desc,
            child.icms_vig_de,
            child.icms_vig_ate,
            child.icms_st_vig_de,
            child.icms_st_vig_ate,
            child.icms_ufdest_vig_de,
            child.icms_ufdest_vig_ate,
            child.icms_ant_vig_de,
            child.icms_ant_vig_ate,
            child.ent_sai,
            child.icms_cst,
            child.icms_aliq_deson,
            child.icms_ant_enc_tr,
            child.mun_orig,
            child.mun_dest,
            child.icms_bc_comp_fcp,
            child.icms_ant_bc_comp_fcp,
            child.icms_st_bc_comp_fcp,
            child.icms_ufdest_bc_comp_fcp,
            child.icms_mot_deson,
            child.icms_st_mva_pos,
            child.icms_st_mva_neg,
            child.icms_st_mva_neut,
            child.packagetotal,
            child.icms_st_perc_fx,
            child.icms_ant_perc_fx,
            child.cnae,
            LPAD(child.MAT_NCM, 8, '0') fullncm,
            cast(null as number) commcodecategoryid,
            cast(null as number(8)) cceffdate,
            child.icms_gene,
            child.icms_dif_aliq_nc,
            child.ICMS_INF_ADIC
            FROM
           (SELECT uf_origem,
                uf_destino,
                mun_orig,
                mun_dest,
                origem,
                destinacao,
                mat_ncm,
                mat_origem, 
                icms_cst
                 FROM brazilsystaxicmscest_stage
                 WHERE     (cest IS NOT NULL AND mat_ex_tipi IS NULL)
                       AND icms_cst NOT IN ('10',
                                            '30',
                                            '60',
                                            '70')
             MINUS
             SELECT uf_origem,
                    uf_destino,
                    mun_orig,
                    mun_dest,
                    origem,
                    destinacao,
                    mat_ncm,
                    mat_origem, 
                    icms_cst
             FROM brazilsystaxicmscest_stage
             WHERE cest IS NULL AND mat_ex_tipi IS NULL)        parent, 
            (SELECT * FROM 
                brazilsystaxicmscest_stage child
               where child.CEST IS NOT NULL AND child.MAT_EX_TIPI IS NULL) child
        WHERE child.UF_ORIGEM = parent.UF_ORIGEM 
        AND child.UF_DESTINO = parent.UF_DESTINO
        AND nvl(child.mun_dest, -1) = nvl(parent.mun_dest, -1)
        AND child.ORIGEM  = parent.ORIGEM 
        AND child.DESTINACAO  = parent.DESTINACAO 
        AND child.MAT_NCM  = parent.mat_ncm
        AND child.MAT_ORIGEM  = parent.MAT_ORIGEM 
        AND child.icms_cst = parent.icms_cst;           

        COMMIT;

        UPDATE brazilprocesslog SET
            status = 1
        WHERE
            procname = 'SP_BRAZILSYSTAXSETUPTABLES1';

        COMMIT;

        fn_insert_message (proc_name || ' ended');
        COMMIT;

    --if no data found then send message that no expirations occured
    EXCEPTION
       WHEN invalidpackagetotal
        THEN
            fn_insert_message('Package Total is higher than Max Package Total');
            COMMIT;

        WHEN OTHERS
        THEN
             -- Rollback any uncomitted work, then log the error
            ROLLBACK;

            errmsg := substr (sqlerrm, 1, 255);

            UPDATE brazilprocesslog SET
                status = 0,
                errormsg = errmsg
            WHERE
                procname = 'SP_BRAZILSYSTAXSETUPTABLES1';

            COMMIT;

            fn_insert_message(proc_name || ' ' || proc_step || ': ' || errmsg);
            COMMIT;

            dbms_output.put_line ('Error occurred: '||sqlerrm);

            RAISE_APPLICATION_ERROR(-20001,errmsg);
    END sp_brazilsystaxsetuptables1;

    PROCEDURE sp_brazilsystaxsetuptables2 IS
    --
    -- To modify this template, edit file PROC.TXT in TEMPLATE
    -- directory of SQL Navigator
    --
    -- Purpose: Briefly explain the functionality of the procedure
    --
    -- MODIFICATION HISTORY
    -- Person      Date    Comments
    -- ---------   ------  -------------------------------------------
        proc_name            CONSTANT VARCHAR2 (500)          := 'SP_BRAZILSYSTAXRULSETUPTABLES2';
        proc_step            VARCHAR2(100);

        errmsg               NVARCHAR2(1000);

        v_matorigemcount     NUMBER(9);
        v_exportid           NUMBER;
        v_systaxcount        NUMBER;
        v_tablecount         NUMBER;
        v_maxpackagetotal    NUMBER;
        v_maxpackageicms     NUMBER;
        v_maxpackageipi      NUMBER;
        v_maxpackagepis      NUMBER;
        v_maxpackagecofins   NUMBER;

        invalidpackagetotal EXCEPTION;
        -- Declare program variables as shown above
    BEGIN
        fn_insert_message (proc_name || ' started');
        COMMIT;

        UPDATE brazilprocesslog SET
            status = 0,
            errormsg = NULL
        WHERE
            procname = 'SP_BRAZILSYSTAXSETUPTABLES2';

        COMMIT;

        --Builds temp table to hold current NCM List, faster rersponse time building the tables then a view
        EXECUTE IMMEDIATE 'truncate table temp_ncmlist';
        INSERT INTO temp_ncmlist SELECT * FROM vi_systaxcommcodelist@dmcp.vertexinc.COM;

        fn_insert_message (proc_name || ' Processing Package Totals');
        COMMIT;

        fn_insert_message (proc_name || ' Starting Base Table Statistics');
        COMMIT;

        dbms_stats.gather_table_stats('BRAZILPROD259','BRAZILSYSTAXICMSCEST_STAGE');
        dbms_stats.gather_table_stats('BRAZILPROD259','BRAZILSYSTAXIPICEST_STAGE');
        dbms_stats.gather_table_stats('BRAZILPROD259','BRAZILSYSTAXPISCEST_STAGE');
        dbms_stats.gather_table_stats('BRAZILPROD259','BRAZILSYSTAXCOFINSCEST_STAGE');

        fn_insert_message (proc_name || ' Completing Base Table Statistics');
        COMMIT;

        fn_insert_message (proc_name || ' Processing ICMS');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'ICMSPACKAGECEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table ICMSPACKAGECEST';
        END IF;

        EXECUTE IMMEDIATE 'CREATE TABLE icmspackagecest PARALLEL
AS
SELECT /*+ PARALLEL(8)*/ DISTINCT
    icms.uf_origem,
    icms.uf_destino,
    ipi_aliq,
    icms_aliq,
    icms_fcp,
    icms_st_aliq,
    icms_st_fcp,
    icms_p_dif,
    icms_ant_aliq,
    icms_ant_fcp,
    icms_st_mva,
    icms_st_mva_aj,
    icms_ant_mva,
    icms_ant_mva_aj,
    icms_ufdest_fcp,
    icms_ufdest_aliq_id,
    icms_ufdest_cst,
    icms_p_red_bc,
    icms_st_p_red_bc,
    icms_ant_p_redbc,
    icms_ufdest_p_red_bc,
    icms.origem,
    icms.mat_origem,
    icms.destinacao,
    cod_natop,
    icms.mat_ncm,
    mat_ex_tipi,
    icms.cest,
    icms.cest_desc,
    icms_vig_de,
    icms_vig_ate,
    icms_st_vig_de,
    icms_st_vig_ate,
    icms_ufdest_vig_de,
    icms_ufdest_vig_ate,
    icms_ant_vig_de,
    icms_ant_vig_ate,
    ent_sai,
    icms_cst,
    icms_aliq_deson,
    icms_ant_enc_tr,
    cast(null as nvarchar2(10)) mun_orig,
    icms.mun_dest,
    icms_bc_comp_fcp,
    icms_ant_bc_comp_fcp,
    icms_st_bc_comp_fcp,
    icms_ufdest_bc_comp_fcp,
    icms_mot_deson,
    icms_st_mva_pos,
    icms_st_mva_neg,
    icms_st_mva_neut,
    icms.packagetotal + nvl(temp.packagetotal, 0) AS packagetotal,
    icms_st_perc_fx,
    icms_ant_perc_fx,
    cnae,
    fullncm,
    cc.commcodecategoryid,
    cc.cceffdate,
    icms_gene,
    icms_dif_aliq_nc,
ICMS_INF_ADIC

FROM
    brazilsystaxicmscest_stage  icms,
    brazilpremiumbaseline temp,
    temp_ncmlist          cc
WHERE
        icms.uf_origem = temp.uf_origem (+)
    AND icms.uf_destino = temp.uf_destino (+)
    AND icms.mat_ncm = temp.mat_ncm (+)
    AND icms.destinacao = temp.destinacao (+)
    AND icms.mat_origem = temp.mat_origem (+)
    AND icms.origem = temp.origem (+)
    AND nvl(icms.mun_dest, - 1) = nvl(temp.mun_dest(+), - 1)
    AND fullncm = ccname';

        fn_insert_message (proc_name || ' Processing PIS');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'PISPACKAGECEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table PISPACKAGECEST';
        END IF;

        EXECUTE IMMEDIATE 'CREATE TABLE pispackagecest PARALLEL
AS
SELECT /*+ PARALLEL(8)*/ DISTINCT
    pis.uf_origem,
    pis.uf_destino,
    pis.origem,
    pis.mat_origem,
    pis.destinacao,
    cod_natop,
    pis.mat_ncm,
    mat_ex_tipi,
    cest,
    cest_desc,
    pis_cst,
    pis_vig_de,
    pis_vig_ate,
    ent_sai,
    pis_aliq,
    pis_p_red_bc,
    pis.mun_orig,
    pis.mun_dest,
    cast(null as varchar2(20)) icms_cst,
    pis.packagetotal + nvl(temp.packagetotal, 0) packagetotal,
    fullncm,
    cc.commcodecategoryid,
    cc.cceffdate
FROM
    brazilsystaxpiscest_stage   pis,
    brazilpremiumbaseline temp,
    temp_ncmlist          cc
WHERE
        pis.uf_origem = temp.uf_origem (+)
    AND pis.uf_destino = temp.uf_destino (+)
    AND pis.mat_ncm = temp.mat_ncm (+)
    AND pis.destinacao = temp.destinacao (+)
    AND pis.mat_origem = temp.mat_origem (+)
    AND pis.origem = temp.origem (+)
    AND nvl(pis.mun_dest, - 1) = nvl(temp.mun_dest(+), - 1)
    AND nvl(pis.mun_orig, - 1) = nvl(temp.mun_orig(+), - 1)
    AND fullncm = ccname';

        fn_insert_message (proc_name || ' Processing COFINS');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'COFINSPACKAGECEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table COFINSPACKAGECEST';
        END IF;

        EXECUTE IMMEDIATE 'CREATE TABLE cofinspackagecest PARALLEL
AS
SELECT /*+ PARALLEL(8)*/ DISTINCT
    cofins.uf_origem,
    cofins.uf_destino,
    cofins.origem,
    cofins.mat_origem,
    cofins.destinacao,
    cod_natop,
    cofins.mat_ncm,
    mat_ex_tipi,
    cest,
    cest_desc,
    cofins_cst,
    cofins_vig_de,
    cofins_vig_ate,
    ent_sai,
    cofins_aliq,
    cofins_p_red_bc,
    cofins.mun_orig,
    cofins.mun_dest,
    cast(null as varchar2(20)) icms_cst,
    cofins.packagetotal + nvl(temp.packagetotal, 0) packagetotal,
    fullncm,
    cc.commcodecategoryid,
    cc.cceffdate
FROM
    brazilsystaxcofinscest_stage cofins,
    brazilpremiumbaseline  temp,
    temp_ncmlist           cc
WHERE
        cofins.uf_origem = temp.uf_origem (+)
    AND cofins.uf_destino = temp.uf_destino (+)
    AND cofins.mat_ncm = temp.mat_ncm (+)
    AND cofins.destinacao = temp.destinacao (+)
    AND cofins.mat_origem = temp.mat_origem (+)
    AND cofins.origem = temp.origem (+)
    AND nvl(cofins.mun_dest, - 1) = nvl(temp.mun_dest(+), - 1)
    AND nvl(cofins.mun_orig, - 1) = nvl(temp.mun_orig(+), - 1)
    AND fullncm = ccname';

        fn_insert_message (proc_name || ' Processing IPI');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'IPIPACKAGECEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table IPIPACKAGECEST';
        END IF;

        EXECUTE IMMEDIATE 'CREATE TABLE ipipackagecest PARALLEL
AS
SELECT/*+ PARALLEL(8)*/ DISTINCT
    ipi.uf_origem,
    ipi.uf_destino,
    ipi.origem,
    ipi.mat_origem,
    ipi.destinacao,
    cod_natop,
    ipi.mat_ncm,
    mat_ex_tipi,
    cest,
    cest_desc,
    ipi_cst,
    ipi_vig_de,
    ipi_vig_ate,
    ent_sai,
    ipi_aliq,
    ipi_p_red_bc,
    ipi_cenq,
    ipi_bc_comp,
    ipi.mun_orig,
    ipi.mun_dest,
    cast(null as varchar2(20)) icms_cst,
    ipi.packagetotal + nvl(temp.packagetotal, 0) packagetotal,
    fullncm,
    cc.commcodecategoryid,
    cc.cceffdate,
IPI_INF_ADIC
FROM
    brazilsystaxipicest_stage   ipi,
    brazilpremiumbaseline temp,
    temp_ncmlist          cc
WHERE
        ipi.uf_origem = temp.uf_origem (+)
    AND ipi.uf_destino = temp.uf_destino (+)
    AND ipi.mat_ncm = temp.mat_ncm (+)
    AND ipi.destinacao = temp.destinacao (+)
    AND ipi.mat_origem = temp.mat_origem (+)
    AND ipi.origem = temp.origem (+)
    AND nvl(ipi.mun_dest, - 1) = nvl(temp.mun_dest(+), - 1)
    AND nvl(ipi.mun_orig, - 1) = nvl(temp.mun_orig(+), - 1)
    AND fullncm = ccname';

        fn_insert_message (proc_name || ' Starting Base Table Indexes');
        COMMIT;

        sp_createindexes_ipicest(0);

        sp_createindexes_piscest(0);

        sp_createindexes_cofinscest(0);

        sp_createindexes_icmscest(0);

        fn_insert_message (proc_name || ' Completed Base Table Indexes');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'BKUP_IPICEST';

        IF v_tablecount > 0 THEN
            EXECUTE IMMEDIATE 'drop table BKUP_IPICEST';
        END IF;

        EXECUTE IMMEDIATE 'ALTER TABLE BRAZILSYSTAXIPICEST_STAGE RENAME TO BKUP_IPICEST';
        EXECUTE IMMEDIATE 'ALTER TABLE IPIPACKAGECEST RENAME TO BRAZILSYSTAXIPICEST_STAGE';

        fn_insert_message (proc_name || ' IPI Backup Complete');
        COMMIT;

        SELECT
            COUNT(*) INTO v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'BKUP_PISCEST';

        IF v_tablecount > 0 THEN
            EXECUTE IMMEDIATE 'drop table BKUP_PISCEST';
        END IF;

        EXECUTE IMMEDIATE 'ALTER TABLE BRAZILSYSTAXPISCEST_STAGE RENAME TO BKUP_PISCEST';
        EXECUTE IMMEDIATE 'ALTER TABLE PISPACKAGECEST RENAME TO BRAZILSYSTAXPISCEST_STAGE';

        fn_insert_message (proc_name || ' PIS Backup Complete');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'BKUP_COFINSCEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table BKUP_COFINSCEST';
        END IF;

        EXECUTE IMMEDIATE 'ALTER TABLE BRAZILSYSTAXCOFINSCEST_STAGE RENAME TO BKUP_COFINSCEST';
        EXECUTE IMMEDIATE 'ALTER TABLE COFINSPACKAGECEST RENAME TO BRAZILSYSTAXCOFINSCEST_STAGE';

        fn_insert_message (proc_name || ' COFINS Backup Complete');
        COMMIT;

        SELECT
            COUNT(*)
        INTO
            v_tablecount
        FROM
            user_tables
        WHERE
            table_name = 'BKUP_ICMSCEST';

        IF (v_tablecount > 0) THEN
            EXECUTE IMMEDIATE 'drop table BKUP_ICMSCEST';
        END IF;

        EXECUTE IMMEDIATE 'ALTER TABLE BRAZILSYSTAXICMSCEST_STAGE RENAME TO BKUP_ICMSCEST';
        EXECUTE IMMEDIATE 'ALTER TABLE ICMSPACKAGECEST RENAME TO BRAZILSYSTAXICMSCEST_STAGE';

        fn_insert_message (proc_name || ' ICMS Backup Complete');
        COMMIT;

        --Package Total Check
        SELECT
            fn_brazilmaxpackagetotal@dmcp.vertexinc.COM
        INTO
            v_maxpackagetotal
        FROM dual;

        SELECT
            MAX(packagetotal)
        INTO
            v_maxpackageicms
        FROM
            brazilsystaxicmscest_stage;

        IF (v_maxpackageicms > v_maxpackagetotal) THEN
            RAISE invalidpackagetotal;
        END IF;

        SELECT
            MAX(packagetotal)
        INTO
            v_maxpackageipi
        FROM
            brazilsystaxipicest_stage;

        IF (v_maxpackageipi > v_maxpackagetotal) THEN
            RAISE invalidpackagetotal;
        END IF;

        SELECT
            MAX(packagetotal)
        INTO
            v_maxpackagepis
        FROM
            brazilsystaxpiscest_stage;

        IF (v_maxpackagepis > v_maxpackagetotal) THEN
            RAISE invalidpackagetotal;
        END IF;

        SELECT
            MAX(packagetotal)
        INTO
            v_maxpackagecofins
        FROM
            brazilsystaxcofinscest_stage;

        IF (v_maxpackagecofins > v_maxpackagetotal) THEN
            RAISE invalidpackagetotal;
        END IF;

/*
-------------------------------------
-- Carl V Singer 2024-07-04 @16:42 --
-------------------------------------
** Hook to call the ICMS tax rule consolidation process.  This is being done here
** until the changes in the SSIS package ChangeProcessingStep2 can be made to call
** this process.
**
** Tasks will be added right after the task "Create Create Base Tables and Indexes Part 2@DMCPRPT"
** which calls the proc SP_BRAZILSYSTAXSETUPTABLES2() of this PL/SQL package gets called).
*/

        pkg_icms_consolidation.load_tmp_icms_consolidation_01;

        pkg_icms_consolidation.load_stats_table;

        pkg_icms_consolidation.load_tmp_icms_consolidation_02
        (
            ip_load_fpip_consolidate_ind   => 'Y',
            ip_load_uniq_cnt_all_lte_1_ind => 'Y',
            ip_truncate_ind                => 'Y'
        );

        pkg_icms_consolidation.refresh_mvs;
-------------------------------------------
-- Carl V Singer 2024-07-04 @16:42 (END) --
-------------------------------------------

        fn_insert_message (proc_name || ' ended');

        COMMIT;

        UPDATE brazilprocesslog SET
            status = 1
        WHERE
            procname = 'SP_BRAZILSYSTAXSETUPTABLES2';

        COMMIT;
    --if no data found then send message that no expirations occured
    EXCEPTION
        WHEN invalidpackagetotal
        THEN
            rollback;

            UPDATE brazilprocesslog SET
                status = 0,
                errormsg = 'Package Total is higher than Max Package Total'
            WHERE
                procname = 'SP_BRAZILSYSTAXSETUPTABLES2';

            fn_insert_message('Error occured: Package Total is higher than Max Package Total');
            COMMIT;

            RAISE_APPLICATION_ERROR(-20001,errmsg);

        WHEN OTHERS
        THEN
            pv_err_msg   := sqlerrm;
            pv_backtrace := dbms_utility.format_error_backtrace;

            -- Rollback any uncomitted work, then log the error
            ROLLBACK;

          --errmsg := substr (sqlerrm, 1, 255);

            UPDATE brazilprocesslog SET
                status = 0,
                errormsg = pv_err_msg  --errmsg
            WHERE
                procname = 'SP_BRAZILSYSTAXSETUPTABLES2';

            COMMIT;

            dbms_output.put_line ('Error occurred: ' || sqlerrm);

            fn_insert_message('Error:'     || NL || pv_err_msg);
            fn_insert_message('Backtrace:' || NL || pv_backtrace);

            RAISE_APPLICATION_ERROR(-20001, pv_err_msg);
    END sp_brazilsystaxsetuptables2;

   PROCEDURE sp_brazilsystax_nonicmsst_cleanup IS
    --
    -- To modify this template, edit file PROC.TXT in TEMPLATE
    -- directory of SQL Navigator
    --
    -- Purpose: Briefly explain the functionality of the procedure
    --
    -- MODIFICATION HISTORY
    -- Person      Date    Comments
    -- ---------   ------  -------------------------------------------

        errmsg               NVARCHAR2(1000);

        proc_name            CONSTANT VARCHAR2 (500) := 'SP_BRAZILSYSTAX_NONICMSST_CLEANUP';
        proc_step            VARCHAR2(100);

        v_matorigemcount     NUMBER(9);
        v_exportid           NUMBER;
        v_systaxcount        NUMBER;
        v_tablecount         NUMBER;
        v_maxpackagetotal    NUMBER;
        v_maxpackageicms     NUMBER;
        v_maxpackageipi      NUMBER;
        v_maxpackagepis      NUMBER;
        v_maxpackagecofins   NUMBER;

        invalidpackagetotal EXCEPTION;

        ------------------------------------------------------------------------
        -- DMOST-1273-Not-Calling-sp_brazilsystax_nonicmsst_cleanup
        ------------------------------------------------------------------------
        -- Per the JIRA ticket, this procedure will NOT be called.
        --
        -- This proc is called via SSIS:
        --     Package: ChangeProcessingStep1
        --        Task: Create Create Base Tables@DMCPRPT
        --
        -- Code for the task:
        --
        --    begin 
        --        pkg_brazil_systax_setup.sp_brazilsystaxsetuptables1(0);
        --        pkg_brazil_systax_setup.SP_BRAZILSYSTAX_NONICMSST_CLEANUP;   -- <-- Should NOT be called
        --        pkg_brazil_systax_setup.SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP;
        --    end;
        --
        -- Until the SSIS changes have been made. An exception E_SKIP will be
        -- added to this procedure to BYPASS the logic entirely.
        --
        -- Once the changes have been made, then this change can be removed.
        ------------------------------------------------------------------------
        E_SKIP exception;
    BEGIN
-----------------------------------------
-- DMOST-1273:  Bypass this logic
-----------------------------------------
        fn_insert_message (proc_name || ' started');
        COMMIT;

        RAISE E_SKIP;

--
--        UPDATE brazilprocesslog SET
--            status = 0,
--            errormsg = NULL
--        WHERE
--            procname = 'SP_BRAZILSYSTAX_NONICMSST_CLEANUP';
--
--        COMMIT;
--
--        fn_insert_message (proc_name || ' Processing ICMS');
--        COMMIT;
--
--        EXECUTE IMMEDIATE 'alter materialized view  mv_nonicmsst_ncmcleanup compile';
--        dbms_mview.REFRESH (LIST => 'mv_nonicmsst_ncmcleanup', METHOD => 'C', ATOMIC_REFRESH => FALSE);
--
--        SELECT
--            COUNT(*)
--        INTO
--            v_tablecount
--        FROM
--            user_tables
--        WHERE
--            table_name = 'ICMS_NONICMSST';
--
--        IF (v_tablecount > 0) THEN
--            EXECUTE IMMEDIATE 'drop table ICMS_NONICMSST';
--        END IF;
--
--        EXECUTE IMMEDIATE 'CREATE TABLE ICMS_NONICMSST PARALLEL
--        AS
--        SELECT /*+ PARALLEL(8)*/ DISTINCT
--            icms.uf_origem,
--            icms.uf_destino,
--            ipi_aliq,
--            icms_aliq,
--            icms_fcp,
--            icms_st_aliq,
--            icms_st_fcp,
--            icms_p_dif,
--            icms_ant_aliq,
--            icms_ant_fcp,
--            icms_st_mva,
--            icms_st_mva_aj,
--            icms_ant_mva,
--            icms_ant_mva_aj,
--            icms_ufdest_fcp,
--            icms_ufdest_aliq_id,
--            icms_ufdest_cst,
--            icms_p_red_bc,
--            icms_st_p_red_bc,
--            icms_ant_p_redbc,
--            icms_ufdest_p_red_bc,
--            icms.origem,
--            icms.mat_origem,
--            icms.destinacao,
--            cod_natop,
--            icms.mat_ncm,
--            CASE WHEN ICMS_CST IN (''10'', ''30'', ''60'', ''70'')
--                THEN MAT_EX_TIPI
--                WHEN TEMP.MAT_NCM IS NOT NULL THEN cast(NULL as number(10))
--                ELSE MAT_EX_TIPI
--                END MAT_EX_TIPI,
--            CASE WHEN ICMS_CST IN (''10'', ''30'', ''60'', ''70'')
--                THEN CEST
--                WHEN TEMP.MAT_NCM IS NOT NULL THEN NULL
--                ELSE CEST
--                END CEST,
--            icms.cest_desc,
--            icms_vig_de,
--            icms_vig_ate,
--            icms_st_vig_de,
--            icms_st_vig_ate,
--            icms_ufdest_vig_de,
--            icms_ufdest_vig_ate,
--            icms_ant_vig_de,
--            icms_ant_vig_ate,
--            ent_sai,
--            icms_cst,
--            icms_aliq_deson,
--            icms_ant_enc_tr,
--            cast(null as nvarchar2(10))  mun_orig,
--            icms.mun_dest,
--            icms_bc_comp_fcp,
--            icms_ant_bc_comp_fcp,
--            icms_st_bc_comp_fcp,
--            icms_ufdest_bc_comp_fcp,
--            icms_mot_deson,
--            icms_st_mva_pos,
--            icms_st_mva_neg,
--            icms_st_mva_neut,
--            packagetotal,
--            icms_st_perc_fx,
--            icms_ant_perc_fx,
--            cnae,
--            CASE WHEN ICMS_CST IN (''10'', ''30'', ''60'', ''70'')
--                THEN cast(FULLNCM as NVARCHAR2(30))
--                WHEN TEMP.MAT_NCM IS NOT NULL THEN  cast(LPAD(TEMP.MAT_NCM, 8, ''0'') as NVARCHAR2(30))
--                ELSE cast(FULLNCM as NVARCHAR2(30))
--                END FULLNCM,
--            cast(null as number) commcodecategoryid,
--            cast(null as number(8)) cceffdate,
--            icms_gene
--        FROM
--            brazilsystaxicmscest_stage  icms,
--            mv_nonicmsst_ncmcleanup temp
--        WHERE
--                icms.uf_origem = temp.uf_origem (+)
--            AND icms.uf_destino = temp.uf_destino (+)
--            AND icms.mat_ncm = temp.mat_ncm (+)
--            AND icms.destinacao = temp.destinacao (+)
--            AND icms.mat_origem = temp.mat_origem (+)
--            AND icms.origem = temp.origem (+)
--            AND nvl(icms.mun_orig, - 1) = nvl(temp.mun_orig(+), - 1)
--            AND nvl(icms.mun_dest, - 1) = nvl(temp.mun_dest(+), - 1)';
--
--        SELECT
--            COUNT(*)
--        INTO
--            v_tablecount
--        FROM
--            user_tables
--        WHERE
--            table_name = 'BKUP_ICMSICMSST';
--
--        IF (v_tablecount > 0) THEN
--            EXECUTE IMMEDIATE 'drop table BKUP_ICMSICMSST';
--        END IF;
--
--        EXECUTE IMMEDIATE 'ALTER TABLE BRAZILSYSTAXICMSCEST_STAGE RENAME TO BKUP_ICMSICMSST';
--        EXECUTE IMMEDIATE 'ALTER TABLE ICMS_NONICMSST RENAME TO BRAZILSYSTAXICMSCEST_STAGE';
--
--        UPDATE brazilprocesslog SET
--                status = 1
--            WHERE
--                procname = 'SP_BRAZILSYSTAX_NONICMSST_CLEANUP';
--
--        fn_insert_message (proc_name || ' ended');
--        COMMIT;

    --if no data found then send message that no expirations occured
    EXCEPTION
    WHEN E_SKIP THEN
        fn_insert_message(proc_name || ' E_SKIP exception per DMOST-1273');
        fn_insert_message(proc_name || ' ended');
        COMMIT;

-----------------------------------------
-- DMOST-1273:  Bypass this logic  (END)
-----------------------------------------

    WHEN OTHERS THEN
         -- Rollback any uncomitted work, then log the error
        ROLLBACK;

        errmsg := substr (sqlerrm, 1, 255);

        UPDATE brazilprocesslog SET
            status = 0,
            errormsg = errmsg
        WHERE
            procname = 'SP_BRAZILSYSTAX_NONICMSST_CLEANUP';

        COMMIT;

        fn_insert_message(proc_name || ' ' || proc_step || ': ' || errmsg);
        COMMIT;

        dbms_output.put_line ('Error occurred: '||sqlerrm);

        RAISE_APPLICATION_ERROR(-20001,errmsg);
    END SP_BRAZILSYSTAX_NONICMSST_CLEANUP;

  PROCEDURE SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP IS
    --
    -- To modify this template, edit file PROC.TXT in TEMPLATE
    -- directory of SQL Navigator
    --
    -- Purpose: Briefly explain the functionality of the procedure
    --
    -- MODIFICATION HISTORY
    -- Person      Date    Comments
    -- ---------   ------  -------------------------------------------

        errmsg               NVARCHAR2(1000);

        proc_name            CONSTANT VARCHAR2 (500) := 'SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP';
        proc_step            VARCHAR2(100);

        v_matorigemcount     NUMBER(9);
        v_exportid           NUMBER;
        v_systaxcount        NUMBER;
        v_tablecount         NUMBER;
        v_maxpackagetotal    NUMBER;
        v_maxpackageicms     NUMBER;
        v_maxpackageipi      NUMBER;
        v_maxpackagepis      NUMBER;
        v_maxpackagecofins   NUMBER;

        invalidpackagetotal EXCEPTION;
        -- Declare program variables as shown above
    BEGIN
        fn_insert_message (proc_name || ' started');
        COMMIT;

        UPDATE brazilprocesslog SET
            status = 0,
            errormsg = NULL
        WHERE
            procname = 'SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP';

        COMMIT;

             fn_insert_message (proc_name || ' IPI LOAD');
        COMMIT;

        --IPI CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT  /*+APPEND*/ INTO brazilsystaxipicest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            ipi_cst,
            ipi_vig_de,
            ipi_vig_ate,
            ent_sai,
            ipi_aliq,
            ipi_p_red_bc,
            ipi_cenq,
            ipi_bc_comp,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate,
            IPI_INF_ADIC
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            NULL AS cest,
            NULL AS cest_desc, -- tgt.cest_desc,
            ipi_cst,
            ipi_vig_de,
            ipi_vig_ate,
            ent_sai,
            ipi_aliq,
            ipi_p_red_bc,
            ipi_cenq,
            ipi_bc_comp,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                           AS packagetotal,
            LPAD(mat_ncm, 8, '0')
                || NVL2(mat_ex_tipi, LPAD(mat_ex_tipi, 2, '0'), NULL) AS fullncm,
            NULL                                        AS commcodecategoryid,
            NULL                                        AS cceffdate,
            IPI_INF_ADIC
        FROM
            brazilsystaxrules
            WHERE CEST IS NOT NULL;

        COMMIT;

        fn_insert_message (proc_name || ' PIS LOAD');
        COMMIT;

        --PIS CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT /*+APPEND*/ INTO brazilsystaxpiscest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            pis_cst,
            pis_vig_de,
            pis_vig_ate,
            ent_sai,
            pis_aliq,
            pis_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            NULL AS cest,
            NULL                                      AS cest_desc,  --tgt.cest_desc,
            pis_cst,
            pis_vig_de,
            pis_vig_ate,
            ent_sai,
            pis_aliq,
            pis_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                         AS packagetotal,
            lpad(mat_ncm, 8, '0')
              || nvl2(mat_ex_tipi, lpad(mat_ex_tipi, 2, '0'), NULL) AS fullncm,
            NULL                                      AS commcodecategoryid,
            NULL                                      AS cceffdate
        FROM
            brazilsystaxrules
            WHERE CEST IS NOT NULL;

        COMMIT;

        fn_insert_message (proc_name || ' COFINS LOAD');
        COMMIT;

        --COFINS CEST
        --This code picks up the new CEST (sub-NCM) categories
        INSERT /*+APPEND*/ INTO brazilsystaxcofinscest_stage
        (
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            cest,
            cest_desc,
            cofins_cst,
            cofins_vig_de,
            cofins_vig_ate,
            ent_sai,
            cofins_aliq,
            cofins_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            packagetotal,
            fullncm,
            commcodecategoryid,
            cceffdate
        )
        SELECT /*+ PARALLEL(8) */ DISTINCT
            uf_origem,
            uf_destino,
            origem,
            mat_origem,
            destinacao,
            cod_natop,
            mat_ncm,
            mat_ex_tipi,
            NULL AS cest,
            NULL                                      AS cest_desc,
            cofins_cst,
            cofins_vig_de,
            cofins_vig_ate,
            ent_sai,
            cofins_aliq,
            cofins_p_red_bc,
            mun_orig,
            mun_dest,
            icms_cst,
            2                                         AS packagetotal,
            lpad(mat_ncm, 8, '0')
              || nvl2(mat_ex_tipi, lpad(mat_ex_tipi, 2, '0'), NULL) AS fullncm,
            NULL                                      AS commcodecategoryid,
            NULL                                      AS cceffdate
        FROM
            brazilsystaxrules
            WHERE CEST IS NOT NULL;

        COMMIT;

        UPDATE brazilprocesslog SET
                status = 1
            WHERE
                procname = 'SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP';

        fn_insert_message (proc_name || ' ended');
        COMMIT;

    --if no data found then send message that no expirations occured
    EXCEPTION
        WHEN OTHERS
        THEN
             -- Rollback any uncomitted work, then log the error
            ROLLBACK;

            errmsg := substr (sqlerrm, 1, 255);

            UPDATE brazilprocesslog SET
                status = 0,
                errormsg = errmsg
            WHERE
                procname = 'SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP';

            COMMIT;

            fn_insert_message(proc_name || ' ' || proc_step || ': ' || errmsg);
            COMMIT;

            dbms_output.put_line ('Error occurred: '||sqlerrm);

            RAISE_APPLICATION_ERROR(-20001,errmsg);
    END SP_BRAZILSYSTAX_FEDERALCEST_CLEANUP;

end pkg_brazil_systax_setup;