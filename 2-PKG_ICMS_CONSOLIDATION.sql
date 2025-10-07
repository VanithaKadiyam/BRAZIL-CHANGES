create or replace PACKAGE               "PKG_ICMS_CONSOLIDATION" AS
      C_MAX_PLS_INTEGER CONSTANT PLS_INTEGER := 2147483647;
 
    --TYPE typ_brazilicms IS TABLE OF stg_brazilicms%ROWTYPE;
 
    --TYPE typ_tmp_rc IS REF CURSOR RETURN vw_icms_consolidation_01%ROWTYPE;
 
      FUNCTION fpip_consolidate
      (
          ip_start_id   IN INTEGER  DEFAULT 0,
          ip_end_id     IN INTEGER  DEFAULT 0 --,
        --ip_query_name IN VARCHAR2 DEFAULT NULL
      )
      RETURN typ_brazilicms_keep_list
      PIPELINED;
 
      FUNCTION fpip_gen_brazilicms_data
      (
          ip_start_id   IN PLS_INTEGER DEFAULT 1,
          ip_end_id     IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER --,
        --ip_query_name IN VARCHAR2 DEFAULT NULL
      )
      RETURN typ_brazilicms_list PIPELINED;
 
      PROCEDURE load_stats_table;
 
      PROCEDURE load_tmp_icms_consolidation_01
      (
          ip_start_id IN PLS_INTEGER DEFAULT 1,
          ip_end_id   IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER  -- max value
      );
 
      PROCEDURE load_tmp_icms_consolidation_02
      (
          ip_load_fpip_consolidate_ind   IN VARCHAR2 DEFAULT 'Y',
          ip_load_uniq_cnt_all_lte_1_ind IN VARCHAR2 DEFAULT 'Y',
          ip_truncate_ind                IN VARCHAR2 DEFAULT 'Y',
          ip_start_id                    IN PLS_INTEGER DEFAULT 1,
          ip_end_id                      IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
      );
 
      PROCEDURE refresh_mvs;
 
      PROCEDURE toggle_debug
      (
          ip_debug_flg IN BOOLEAN DEFAULT FALSE,
          ip_query_str IN CLOB    DEFAULT NULL
      );
  END pkg_icms_consolidation; 
  /
  
  
 create or replace PACKAGE BODY "PKG_ICMS_CONSOLIDATION" AS
     PROCEDURE put_line
     (
         ip_scope    IN VARCHAR2,
         ip_line_num IN INTEGER,
         ip_str      IN VARCHAR2,
         ip_type     IN VARCHAR2 := 'DEBUG'
     )
     IS
         v_str VARCHAR2(4000);
     BEGIN
         v_str := ip_scope || '[' || ip_line_num || '] ' || ip_str;
 
         $IF $$logger_flg $THEN
             IF (upper(ip_type) = 'ERROR') THEN
                 logger.log_error
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             ELSIF (upper(ip_type) = 'INFO') THEN
                 logger.log_info
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             ELSE  -- default DEBUG
                 logger.log
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             END IF;
         $ELSE
             dbms_output.put_line(v_str);
         $END
     END put_line;
 
     PROCEDURE send_email (ip_subject_text IN VARCHAR2) IS
         v_prefix_str VARCHAR2(100) := 'send_email: ';
     BEGIN
         NULL;
 
 --        utl_mail.send
 --        (
 --            mime_type  => 'text/html',
 --            sender     => 'ICMS_TaxRule_Consolidation_DO_NOT_REPLY@VertexInc.com',
 --            recipients => 'OSeriesDataManagerGroup@vertexinc.com',
 --            subject    => ip_subject_text,
 --            message    => NULL
 --        );    
     EXCEPTION
     WHEN OTHERS THEN
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
     END send_email;
 
     FUNCTION fpip_consolidate
     (
         ip_start_id IN INTEGER  DEFAULT 0,
         ip_end_id   IN INTEGER  DEFAULT 0
     )
     RETURN typ_brazilicms_keep_list
     PIPELINED
     IS
         CURSOR c_brazilicms (cp_start_id IN INTEGER := 1, cp_end_id IN INTEGER := 1) IS
         WITH tbl AS
         (
             SELECT
               --(SELECT COUNT(*) FROM TABLE(tbl.brazilicms_data)) AS nt_row_cnt,
                 tbl.*
             FROM
                 TABLE(pkg_icms_consolidation.fpip_gen_brazilicms_data(cp_start_id, cp_end_id)) tbl
             ORDER BY
                 hash_str
         )
         SELECT
             hash_str,
             uf_origem,
             uf_destino,
             origem,
             mat_origem,
             destinacao,
             mat_ncm,
             mat_ex_tipi,
             cest,
             icms_cst,
             mun_dest,
           --mun_orig,
             brazilicms_data
         FROM
             tbl;
 
         TYPE typ_brazilicms_arr IS TABLE OF c_brazilicms%ROWTYPE;
         t_tmp_rows typ_brazilicms_arr;
 
         TYPE typ_row_id_list IS TABLE OF VARCHAR2(30) INDEX BY BINARY_INTEGER;
 
         t_loser_row_id  typ_vc2_list;
         t_result_row_id typ_vc2_list;
         t_source_row_id typ_vc2_list;
         t_winner_row_id typ_vc2_list;
         t_winner_column typ_vc2_list;
         t_winner_rate   typ_num_list;
 
         t_brazilicms typ_brazilicms_nt;
 
         v_rtn_name         VARCHAR2(30) := 'FPIP_CONSOLIDATE';
         v_str              VARCHAR2(1000);
 
         v_max_pipe_cnt INTEGER;
         v_pipe_cnt     INTEGER;
 
         PROCEDURE get_winner 
         (
             ipt_brazilicms   IN typ_brazilicms_nt,
             opt_row_id      OUT NOCOPY typ_vc2_list,
             opt_column_name OUT NOCOPY typ_vc2_list,
             opt_winner_rate OUT NOCOPY typ_num_list
         )
         IS
             v_json VARCHAR2(4000);
 
             v_rtn_name VARCHAR2(30) := 'GET_WINNER';
         BEGIN
 --            $IF $$timing_flg $THEN
 --            put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
 --            $END
 
             WITH tbl AS
             (
                 SELECT *
                 FROM
                     TABLE(ipt_brazilicms)
             )
             SELECT
                 guid,
                 'DEPRECATED' as icms_consolidation_column,
                 taxrate_master_final
             BULK COLLECT INTO
                 opt_row_id, opt_column_name, opt_winner_rate
             FROM
                 fmac_icms_max_rate_sql(tbl) icmsrate
           WHERE
               row_num = 1;
 --            ORDER BY
 --                rnk;
 
             $IF $$debug_flg $THEN
             FOR r_item IN
             (
                 SELECT
                     guid,
                     json_serialize
                     (
                         json_object
                         (
                             icms_st_mva,
                             icms_st_mva_pos,
                             icms_st_mva_neg,
                             icms_st_mva_neut,
                             icms_st_mva_aj,
                             icms_st_perc_fx,
                             icms_st_aliq,
                             icms_st_p_red_bc,
                             icms_ufdest_aliq_id,
                             icms_ufdest_p_red_bc,
                             icms_ant_mva,
                             icms_ant_mva_aj,
                             icms_ant_perc_fx,
                             icms_ant_aliq,
                             icms_ant_p_redbc,
                             icms_aliq,
                             icms_p_red_bc
                         )
                         pretty
                     ) as json                
                 FROM
                     TABLE(ipt_brazilicms)            
             )
             LOOP
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || r_item.guid || '] json: ' || chr(10) || r_item.json);
             END LOOP;
 
             FOR r_item IN
             (
                 WITH tbl AS
                 (
                     SELECT *
                     FROM
                         TABLE(ipt_brazilicms)
                 )
                 SELECT
                     guid,
                     'DEPRECATED' as icms_consolidation_column,
                     taxrate_master_final
                 FROM
                     fmac_icms_max_rate_sql(tbl) icmsrate
               WHERE
                   row_num = 1
             )
             LOOP
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || r_item.guid || ']taxrate_master_final: ' || r_item.taxrate_master_final);
             END LOOP;
 
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '     opt_row_id.COUNT: ' || opt_row_id.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_column_name.COUNT: ' || opt_column_name.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_winner_rate.COUNT: ' || opt_winner_rate.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '     opt_row_id[1]: ' || opt_row_id(opt_row_id.FIRST));
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_column_name[1]: ' || opt_column_name(opt_column_name.FIRST));
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_winner_rate[1]: ' || opt_winner_rate(opt_column_name.FIRST));
             $END
 
 --            $IF $$timing_flg $THEN
 --            put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
 --            $END
         END get_winner;
     BEGIN
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
         $END
 
         OPEN c_brazilicms (ip_start_id, ip_end_id);
 
         if (ip_end_id > ip_start_id) then
             v_max_pipe_cnt := (ip_end_id - ip_start_id) + 1;
         else
             v_max_pipe_cnt := 0;
         end if;
 
         v_pipe_cnt := 0;
 
         LOOP
             $IF $$debug_flg $THEN
             dbms_output.new_line;
             $END
 
             FETCH c_brazilicms BULK COLLECT INTO t_tmp_rows LIMIT 100;
             EXIT WHEN t_tmp_rows.COUNT = 0;
 
             $IF $$debug_flg $THEN
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_tmp_rows.COUNT: ' || t_tmp_rows.COUNT);
             $END
 
             FOR v_idx IN 1..t_tmp_rows.COUNT LOOP
                 $IF $$debug_flg $THEN
                 v_str := t_tmp_rows(v_idx).hash_str;
                 $END
 
                 t_brazilicms := t_tmp_rows(v_idx).brazilicms_data;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_brazilicms.COUNT: ' || t_brazilicms.COUNT);
 
                 IF (t_brazilicms.COUNT = 2) then
                     FOR v_dbg_idx in 1..t_brazilicms.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- GUID: ' || t_brazilicms(v_dbg_idx).guid || chr(10));
                     END LOOP;
                 END IF;
                 $END
 
                 -- No point in going through the process of determining a "winner"
                 -- since there is only a single item
                 IF (t_brazilicms.COUNT = 1) THEN
                     PIPE ROW
                     (
                         typ_brazilicms_keep_item
                         (
                             row_id                  => t_brazilicms(1).guid,
                             hash_str                => t_tmp_rows(v_idx).hash_str,
                             keep_ind                => 'Y',
                             winning_column_name     => 'DEPRECATED',
                             winning_master_tax_rate => NULL
                         )
                     );
                 ELSE
                     WITH tbl AS
                     (
                         select
                             guid
                         from
                             table(t_brazilicms) tbl                
                     )
                     SELECT
                         guid AS row_id
                     BULK COLLECT INTO t_source_row_id
                     FROM tbl;
                         /*brazilicms*/ /*brazilicms_20211210*/
 
                     IF (v_idx > 1) THEN
                         t_winner_row_id.DELETE;
                         t_winner_column.DELETE;
                         t_winner_rate.DELETE;
                     END IF;
 
                     get_winner
                     (
                         ipt_brazilicms  => t_brazilicms,
                         opt_row_id      => t_winner_row_id,
                         opt_column_name => t_winner_column,
                         opt_winner_rate => t_winner_rate
                     );
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_source_row_id.COUNT: ' || t_source_row_id.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_row_id.COUNT: ' || t_winner_row_id.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_column.COUNT: ' || t_winner_column.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ':   t_winner_rate.COUNT: ' || t_winner_rate.COUNT);
                     $END
 
 -- The logic for setting the T_RESULT_ROW_ID array is NOT NEEDED b/c the
 -- get_winner() proc will only ever return a SINGLE row (if one was found).
 --
 -- Every other row, therefore is a "loser".
 
                     IF (t_winner_row_id.COUNT = 0) THEN
                         t_winner_row_id := typ_vc2_list(t_source_row_id(1));  -- arbitrarily select a ROWID value
                         t_loser_row_id  := t_source_row_id MULTISET EXCEPT t_winner_row_id;
                     ELSE  -- There is a winner
                         t_loser_row_id  := t_source_row_id MULTISET EXCEPT t_winner_row_id;
                     END IF;
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_row_id.COUNT: ' || t_winner_row_id.COUNT);
 
                     FOR v_dbg_idx in 1..t_winner_row_id.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_winner_row_id(v_dbg_idx));
                     END LOOP;
 
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ' --');
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_column.COUNT: ' || t_winner_column.COUNT);
 
                     FOR v_dbg_idx in 1..t_winner_column.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_winner_column(v_dbg_idx));
                     END LOOP;
 
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ' --');
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_loser_row_id.COUNT: ' || t_loser_row_id.COUNT);
 
                     FOR v_dbg_idx in 1..t_loser_row_id.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_loser_row_id(v_dbg_idx));
                     END LOOP;
                     $END
 
                     FOR v_win_idx in 1..t_winner_row_id.COUNT LOOP
                         BEGIN
                             PIPE ROW
                             (
                               --typ_brazilicms_keep_item(t_winner_row_id(v_win_idx), 'Y', t_winner_column(v_win_idx))
                                 typ_brazilicms_keep_item
                                 (
                                     row_id                  => t_winner_row_id(v_win_idx),
                                     hash_str                => t_tmp_rows(v_idx).hash_str,
                                     keep_ind                => CASE WHEN v_win_idx = 1 THEN 'Y' ELSE 'N' END,
                                     winning_column_name     => t_winner_column(v_win_idx),
                                     winning_master_tax_rate => t_winner_rate(v_win_idx)
                                 )
                             );
                         EXCEPTION
                         WHEN OTHERS THEN
                             -- In this case, there was no true winner row; therefore, an entry from the T_SOURCE_ROW_ID was
                             -- chosen, which means that none of the 13 columns was found to have a winning value.
                             IF ((sqlcode = -6533) AND (t_winner_column.COUNT = 0)) THEN
                                 PIPE ROW
                                 (
                                   --typ_brazilicms_keep_item(t_winner_row_id(v_win_idx), 'Y', 'NONE')
                                     typ_brazilicms_keep_item
                                     (
                                         row_id                  => t_winner_row_id(v_win_idx),
                                         hash_str                => t_tmp_rows(v_idx).hash_str,
                                         keep_ind                => 'Y',
                                         winning_column_name     => 'NONE',
                                         winning_master_tax_rate => NULL
                                     )
                                 );
                             END IF;
                         END;
 
                         v_pipe_cnt := v_pipe_cnt + 1;
                     END LOOP;
 
                     FOR v_lose_idx in 1..t_loser_row_id.COUNT LOOP
                         PIPE ROW
                         (
                           --typ_brazilicms_keep_item(t_loser_row_id(v_lose_idx), 'N', NULL)
                             typ_brazilicms_keep_item
                             (
                                 row_id                  => t_loser_row_id(v_lose_idx),
                                 hash_str                => t_tmp_rows(v_idx).hash_str,
                                 keep_ind                => 'N',
                                 winning_column_name     => NULL,
                                 winning_master_tax_rate => NULL
                             )
                         );
 
                         v_pipe_cnt := v_pipe_cnt + 1;
                     END LOOP;
                 END IF;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': v_pipe_cnt: ' || v_pipe_cnt || chr(10));
                 $END
 
                 -- need to have this check in TWO places (see below) to make sure
                 -- not to exceed the total number of rows to be piped
                 IF ((v_max_pipe_cnt > 0) AND (v_pipe_cnt >= v_max_pipe_cnt)) THEN
                     raise NO_DATA_NEEDED;
                 END IF;
             END LOOP;
 
             IF ((v_max_pipe_cnt > 0) AND (v_pipe_cnt >= v_max_pipe_cnt)) THEN
                 raise NO_DATA_NEEDED;
             END IF;
         END LOOP;
 
         CLOSE c_brazilicms;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RETURN;
     EXCEPTION
     WHEN NO_DATA_NEEDED THEN
         NULL;
 
     WHEN OTHERS THEN
         IF (c_brazilicms%ISOPEN) THEN
             CLOSE c_brazilicms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         raise_application_error
         (
             -20000, 
                 'Error:' || chr(10) || chr(10) || sqlerrm || chr(10) || chr(10) ||
             'Backtrace:' || chr(10) || dbms_utility.format_error_backtrace
         );
     END fpip_consolidate;
 
     /*
     ** The input params IP_START_ID and IP_END_ID are reserved for future use.
     */
     FUNCTION fpip_gen_brazilicms_data
     (
         ip_start_id   IN PLS_INTEGER DEFAULT 1,
         ip_end_id     IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     RETURN typ_brazilicms_list PIPELINED
     IS
         rc_icms SYS_REFCURSOR;
 
         type typ_icms_arr is table of vw_brazilicms_data%ROWTYPE;
 
         t_icms       typ_icms_arr;
         t_brazilicms typ_brazilicms_nt := typ_brazilicms_nt();
 
         r_brazilicms      typ_brazilicms_rec;
 
         v_obj          PLS_INTEGER;
 
         v_fetch_cnt PLS_INTEGER := 0;
         v_pipe_cnt  PLS_INTEGER := 0;
 
         $IF $$debug_flg $THEN
         v_dbg_fetch_cnt PLS_INTEGER := 0;
         v_max_fetch_cnt PLS_INTEGER := 1;
         $END
 
         v_rtn_name VARCHAR2(30) := 'FPIP_GEN_BRAZILICMS_DATA';
 
         $IF $$debug_flg $THEN
         E_SKIP EXCEPTION;
         $END
     BEGIN
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
         $END
 
         v_fetch_cnt := 0;
 
         $IF $$debug_flg $THEN
         SELECT
             COUNT(*)
         INTO
             v_max_fetch_cnt
         FROM
             tmp_icms_consolidation_sample;
 
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_max_fetch_cnt: ' || v_max_fetch_cnt);        
         $END
 
         OPEN rc_icms FOR
         SELECT
             hash_str,
             next_hash_str,
             row_cnt,
             icms_cst,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
             mun_orig,
             mat_origem,
             mat_ncm,
             mat_ex_tipi,
             guid,  
             ipi_aliq,
             icms_fcp,
             icms_aliq,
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
             cod_natop,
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
             icms_aliq_deson,
             icms_ant_enc_tr,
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
             icms_gene
         FROM
             vw_brazilicms_data;
 
         LOOP
             FETCH rc_icms BULK COLLECT INTO t_icms LIMIT 500;
             EXIT WHEN t_icms.COUNT = 0;
 
             $IF $$debug_flg $THEN
             v_dbg_fetch_cnt := v_dbg_fetch_cnt + 1;
 
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_dbg_fetch_cnt || '] t_icms.COUNT: ' || t_icms.COUNT);
             $END
 
             -- Since there could be rows tied to the latest FETCHed HASH_STR value (rows spanning FETCHes),
             -- get any remaining rows (requires fetching 1 or more additional rows above T_ICMS.COUNT).
             <<get_remaining_rows>>
             DECLARE
                 v_rtn_name VARCHAR2(30) := 'GET_REMAINING_ROWS';
             BEGIN
                 IF (t_icms(t_icms.COUNT).hash_str = t_icms(t_icms.COUNT).next_hash_str) THEN
                     LOOP
                         t_icms.EXTEND;
 
                         FETCH rc_icms INTO t_icms(t_icms.COUNT);
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_icms.COUNT: ' || t_icms.COUNT);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'hash_str: ' || t_icms(t_icms.COUNT).hash_str);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'next_hash_str: ' || t_icms(t_icms.COUNT).next_hash_str);
                         $END
 
                         IF (t_icms(t_icms.COUNT).hash_str <> t_icms(t_icms.COUNT).next_hash_str) THEN
                             $IF $$debug_flg $THEN
                             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- Next record [' || to_char(t_icms.COUNT + 1) || '] has a different hash string');
                             $END
 
                             EXIT;
                         END IF;
                     END LOOP;
                 END IF;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '--' || chr(10) || 't_icms.COUNT: ' || t_icms.COUNT);
                 $END
             END get_remaining_rows;
 
            v_fetch_cnt := v_fetch_cnt + t_icms.COUNT;
 
            v_pipe_cnt := 0;
 
            -- Pipe out the rows from T_ICMS collection
            <<pipe_rows>>  -- This CANNOT be in a local proc due to the use of PIPE ROW (PLS-00629: PIPE statement cannot be used in non-pipelined functions)
            DECLARE
                 v_hash_str  VARCHAR2(100);
 
                 v_idx       PLS_INTEGER;
                 v_start_idx PLS_INTEGER;
                 v_end_idx   PLS_INTEGER;
 
                 v_rtn_name VARCHAR2(30) := 'PIPE_ROWS';
             BEGIN
                 v_idx := 1;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_brazilicms.COUNT: ' || t_brazilicms.COUNT);
                 $END
 
                 WHILE v_idx <= t_icms.COUNT LOOP
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] hash_str: ' || t_icms(v_idx).hash_str);
                     $END
 
                     v_start_idx := v_idx;
                     v_end_idx   := ((v_idx + t_icms(v_idx).row_cnt) - 1);
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] v_start_idx: ' || v_start_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] v_end_idx: '   || v_end_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] hash_str: '    || t_icms(v_start_idx).hash_str);
                     $END
 
                     t_brazilicms.DELETE;
 
                     FOR v_idx2 in v_start_idx..v_end_idx LOOP
                         $IF $$debug_flg $THEN
                         DECLARE
                             v_json varchar2(4000);
                         BEGIN
                             SELECT
                                 json_serialize
                                 (
                                     json_object
                                     (
                                         KEY 'icms_st_mva'          VALUE t_icms(v_idx2).icms_st_mva,
                                         KEY 'icms_st_mva_pos'      VALUE t_icms(v_idx2).icms_st_mva_pos,
                                         KEY 'icms_st_mva_neg'      VALUE t_icms(v_idx2).icms_st_mva_neg,
                                         KEY 'icms_st_mva_neut'     VALUE t_icms(v_idx2).icms_st_mva_neut,
                                         KEY 'icms_st_mva_aj'       VALUE t_icms(v_idx2).icms_st_mva_aj,
                                         KEY 'icms_st_perc_fx'      VALUE t_icms(v_idx2).icms_st_perc_fx,
                                         KEY 'icms_st_aliq'         VALUE t_icms(v_idx2).icms_st_aliq,
                                         KEY 'icms_st_p_red_bc'     VALUE t_icms(v_idx2).icms_st_p_red_bc,
                                         KEY 'icms_ufdest_aliq_id'  VALUE t_icms(v_idx2).icms_ufdest_aliq_id,
                                         KEY 'icms_ufdest_p_red_bc' VALUE t_icms(v_idx2).icms_ufdest_p_red_bc,
                                         KEY 'icms_ant_mva'         VALUE t_icms(v_idx2).icms_ant_mva,
                                         KEY 'icms_ant_mva_aj'      VALUE t_icms(v_idx2).icms_ant_mva_aj,
                                         KEY 'icms_ant_perc_fx'     VALUE t_icms(v_idx2).icms_ant_perc_fx,
                                         KEY 'icms_ant_aliq'        VALUE t_icms(v_idx2).icms_ant_aliq,
                                         KEY 'icms_ant_p_redbc'     VALUE t_icms(v_idx2).icms_ant_p_redbc,
                                         KEY 'icms_aliq'            VALUE t_icms(v_idx2).icms_aliq,
                                         KEY 'icms_p_red_bc'        VALUE t_icms(v_idx2).icms_p_red_bc
                                     )
                                     pretty
                                 )
                             INTO
                                 v_json
                             FROM dual;
 
                             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx2 || '] json: ' || v_json);
                         END;
 
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] next_hash_str: ' || t_icms(v_idx2).next_hash_str);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] t_brazilicms.COUNT [BEFORE]: ' || t_brazilicms.COUNT);
                         $END
 
                         r_brazilicms :=
                             typ_brazilicms_rec
                             (
                                 guid                    => t_icms(v_idx2).guid,
                                 hash_str                => t_icms(v_idx2).hash_str,
                                 mun_orig                => t_icms(v_idx2).mun_orig,
                                 ipi_aliq                => t_icms(v_idx2).ipi_aliq,
                                 icms_aliq               => t_icms(v_idx2).icms_aliq,
                                 icms_fcp                => t_icms(v_idx2).icms_fcp,
                                 icms_st_aliq            => t_icms(v_idx2).icms_st_aliq,
                                 icms_st_fcp             => t_icms(v_idx2).icms_st_fcp,
                                 icms_p_dif              => t_icms(v_idx2).icms_p_dif,
                                 icms_ant_aliq           => t_icms(v_idx2).icms_ant_aliq,
                                 icms_ant_fcp            => t_icms(v_idx2).icms_ant_fcp,
                                 icms_st_mva             => t_icms(v_idx2).icms_st_mva,
                                 icms_st_mva_aj          => t_icms(v_idx2).icms_st_mva_aj,
                                 icms_ant_mva            => t_icms(v_idx2).icms_ant_mva,
                                 icms_ant_mva_aj         => t_icms(v_idx2).icms_ant_mva_aj,
                                 icms_ufdest_fcp         => t_icms(v_idx2).icms_ufdest_fcp,
                                 icms_ufdest_aliq_id     => t_icms(v_idx2).icms_ufdest_aliq_id,
                                 icms_ufdest_cst         => t_icms(v_idx2).icms_ufdest_cst,
                                 icms_p_red_bc           => t_icms(v_idx2).icms_p_red_bc,
                                 icms_st_p_red_bc        => t_icms(v_idx2).icms_st_p_red_bc,
                                 icms_ant_p_redbc        => t_icms(v_idx2).icms_ant_p_redbc,
                                 icms_ufdest_p_red_bc    => t_icms(v_idx2).icms_ufdest_p_red_bc,
                                 cod_natop               => t_icms(v_idx2).cod_natop,
                                 cest_desc               => t_icms(v_idx2).cest_desc,
                                 icms_vig_de             => t_icms(v_idx2).icms_vig_de,
                                 icms_vig_ate            => t_icms(v_idx2).icms_vig_ate,
                                 icms_st_vig_de          => t_icms(v_idx2).icms_st_vig_de,
                                 icms_st_vig_ate         => t_icms(v_idx2).icms_st_vig_ate,
                                 icms_ufdest_vig_de      => t_icms(v_idx2).icms_ufdest_vig_de,
                                 icms_ufdest_vig_ate     => t_icms(v_idx2).icms_ufdest_vig_ate,
                                 icms_ant_vig_de         => t_icms(v_idx2).icms_ant_vig_de,
                                 icms_ant_vig_ate        => t_icms(v_idx2).icms_ant_vig_ate,
                                 ent_sai                 => t_icms(v_idx2).ent_sai,
                                 icms_aliq_deson         => t_icms(v_idx2).icms_aliq_deson,
                                 icms_ant_enc_tr         => t_icms(v_idx2).icms_ant_enc_tr,
                                 icms_bc_comp_fcp        => t_icms(v_idx2).icms_bc_comp_fcp,
                                 icms_ant_bc_comp_fcp    => t_icms(v_idx2).icms_ant_bc_comp_fcp,
                                 icms_st_bc_comp_fcp     => t_icms(v_idx2).icms_st_bc_comp_fcp,
                                 icms_ufdest_bc_comp_fcp => t_icms(v_idx2).icms_ufdest_bc_comp_fcp,
                                 icms_mot_deson          => t_icms(v_idx2).icms_mot_deson,
                                 icms_st_mva_pos         => t_icms(v_idx2).icms_st_mva_pos,
                                 icms_st_mva_neg         => t_icms(v_idx2).icms_st_mva_neg,
                                 icms_st_mva_neut        => t_icms(v_idx2).icms_st_mva_neut,
                                 packagetotal            => t_icms(v_idx2).packagetotal,
                                 icms_st_perc_fx         => t_icms(v_idx2).icms_st_perc_fx,
                                 icms_ant_perc_fx        => t_icms(v_idx2).icms_ant_perc_fx,
                                 cnae                    => t_icms(v_idx2).cnae,
                                 fullncm                 => t_icms(v_idx2).fullncm,
                                 commcodecategoryid      => t_icms(v_idx2).commcodecategoryid,
                                 cceffdate               => t_icms(v_idx2).cceffdate,
                                 icms_gene               => t_icms(v_idx2).icms_gene                                
                             );
 
 /*
                                 nvl(t_icms(v_idx2).ipi_aliq,                -1),
                                 nvl(t_icms(v_idx2).icms_aliq,               -1),
                                 nvl(t_icms(v_idx2).icms_fcp,                -1),
                                 nvl(t_icms(v_idx2).icms_st_aliq,            -1),
                                 nvl(t_icms(v_idx2).icms_st_fcp,             -1),
                                 nvl(t_icms(v_idx2).icms_p_dif,              -1),
                                 nvl(t_icms(v_idx2).icms_ant_aliq,           -1),
                                 nvl(t_icms(v_idx2).icms_ant_fcp,            -1),
                                 nvl(t_icms(v_idx2).icms_st_mva,             -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_aj,          -1),
                                 nvl(t_icms(v_idx2).icms_ant_mva,            -1),
                                 nvl(t_icms(v_idx2).icms_ant_mva_aj,         -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_fcp,         -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_aliq_id,     -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_cst,         -1),
                                 nvl(t_icms(v_idx2).icms_p_red_bc,           -1),
                                 nvl(t_icms(v_idx2).icms_st_p_red_bc,        -1),
                                 nvl(t_icms(v_idx2).icms_ant_p_redbc,       '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_p_red_bc,    -1),
                                 nvl(t_icms(v_idx2).cod_natop,              '-1'),
                                 nvl(t_icms(v_idx2).cest_desc,              '-1'),
                                 nvl(t_icms(v_idx2).icms_vig_de,            '-1'),
                                 nvl(t_icms(v_idx2).icms_vig_ate,           '-1'),
                                 nvl(t_icms(v_idx2).icms_st_vig_de,         '-1'),
                                 nvl(t_icms(v_idx2).icms_st_vig_ate,        '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_vig_de,     '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_vig_ate,    '-1'),
                                 nvl(t_icms(v_idx2).icms_ant_vig_de,        '-1'),
                                 nvl(t_icms(v_idx2).icms_ant_vig_ate,       '-1'),
                                 nvl(t_icms(v_idx2).ent_sai,                '-1'),
                                 nvl(t_icms(v_idx2).icms_aliq_deson,         -1),
                                 nvl(t_icms(v_idx2).icms_ant_enc_tr,         -1),
                                 nvl(t_icms(v_idx2).icms_bc_comp_fcp,        -1),
                                 nvl(t_icms(v_idx2).icms_ant_bc_comp_fcp,    -1),
                                 nvl(t_icms(v_idx2).icms_st_bc_comp_fcp,     -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_bc_comp_fcp, -1),
                                 nvl(t_icms(v_idx2).icms_mot_deson,          -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_pos,         -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_neg,         -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_neut,        -1),
                                 nvl(t_icms(v_idx2).packagetotal,            -1),
                                 nvl(t_icms(v_idx2).icms_st_perc_fx,         -1),
                                 nvl(t_icms(v_idx2).icms_ant_perc_fx,        -1),
                                 nvl(t_icms(v_idx2).cnae,                   '-1'),
                                 nvl(t_icms(v_idx2).fullncm,                '-1'),
                                 nvl(t_icms(v_idx2).commcodecategoryid,      -1),
                                 nvl(t_icms(v_idx2).cceffdate,               -1),
                                 nvl(t_icms(v_idx2).icms_gene,              '-1')
 */
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] r_brazilicms.guid: ' || r_brazilicms.guid);
                         $END
 
                         t_brazilicms.EXTEND;
                         t_brazilicms(t_brazilicms.LAST) := r_brazilicms;
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] t_brazilicms.COUNT [AFTER]: ' || t_brazilicms.COUNT);
                         $END
 
                         v_idx := v_idx + 1;
                     END LOOP;  -- FOR v_idx2
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_start_idx || '] piping row...');
                     $END
 
                     PIPE ROW
                     (
                         typ_brazilicms_item
                         (
                             hash_str        => t_icms(v_start_idx).hash_str,
                             uf_origem       => t_icms(v_start_idx).uf_origem,
                             uf_destino      => t_icms(v_start_idx).uf_destino,
                             origem          => t_icms(v_start_idx).origem,
                             mat_origem      => t_icms(v_start_idx).mat_origem,
                             destinacao      => t_icms(v_start_idx).destinacao,
                             mat_ncm         => t_icms(v_start_idx).mat_ncm,
                             mat_ex_tipi     => t_icms(v_start_idx).mat_ex_tipi,
                             cest            => t_icms(v_start_idx).cest,
                             icms_cst        => t_icms(v_start_idx).icms_cst,
                             mun_dest        => t_icms(v_start_idx).mun_dest,
                             brazilicms_data => t_brazilicms
                           --t_icms(v_start_idx).mun_orig
                         )
                     );
 
                     v_pipe_cnt := v_pipe_cnt + 1;
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_idx: ' || v_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_pipe_cnt: ' || v_pipe_cnt);
                     $END
                 END LOOP;  --WHILE
 
                 t_brazilicms.DELETE;            
             END pipe_rows;
 
             $IF $$debug_flg $THEN
             IF (v_dbg_fetch_cnt >= v_max_fetch_cnt) THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'Max fetch count of [' || v_max_fetch_cnt || '] has been reached');
                 RAISE E_SKIP;
             END IF;
             $END
         END LOOP;
 
         $IF $$debug_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_pipe_cnt: ' || v_pipe_cnt);
         $END
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RETURN;
     EXCEPTION
     $IF $$debug_flg $THEN
     WHEN E_SKIP THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'E_SKIP exception');        
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- v_pipe_cnt: ' || v_pipe_cnt);
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
     $END
     WHEN OTHERS THEN
         $IF $$debug_flg $THEN
         put_line (ip_type => 'ERROR', ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => sqlerrm);
         put_line (ip_type => 'ERROR', ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         $END
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RAISE;
     END fpip_gen_brazilicms_data;
 
     --------------------------
     -- CVS 2022-01-05 13:15 --
     ----------------------------------------------------------------------------
     -- IP_START_ID and IP_END_ID are NOT being used.  Reserved for use with
     -- DBMS_PARALLEL_EXECUTE.  (TODO)
     ----------------------------------------------------------------------------
     PROCEDURE load_tmp_icms_consolidation_01
     (
         ip_start_id IN PLS_INTEGER DEFAULT 1,
         ip_end_id   IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     IS
         v_row_cnt integer := 0;
         v_prefix_str varchar2(100) := 'load_tmp_icms_consolidation_01[' || ip_start_id || ', ' || ip_end_id || ']: ';        
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_01) Has STARTED (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_01',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_02',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEXes');
 
         EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_01';
         EXECUTE IMMEDIATE 'TRUNCATE TABLE err$tmp_icms_consolidation_01';
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE tables');
 
         INSERT /*+ APPEND */ INTO tmp_icms_consolidation_01
         (
             --row_num,
             hash_str,
             icms_cst,
             priority_rank,
             icms_cst_priority_value,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
           --mun_orig,       -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
             mat_origem,
             mat_ncm,
             mat_ex_tipi
         )
         WITH tbl1 AS
         (
             SELECT DISTINCT
                 nvl(ticms.icms_cst, '-1')  AS icms_cst,
                 pri.priority_value         AS icms_cst_priority_value,
                 ticms.uf_origem,
                 ticms.uf_destino,
                 nvl(ticms.mun_dest, '-1')  AS mun_dest,
               --nvl(ticms.mun_orig, '-1')  AS mun_orig,
                 ticms.mat_ncm,
                 nvl(ticms.mat_ex_tipi, -1) AS mat_ex_tipi,
                 nvl(ticms.cest, '-1')      AS cest,
                 ticms.origem,
                 ticms.destinacao,
                 ticms.mat_origem
             FROM
                 brazilsystaxicmscest_stage ticms
                 LEFT JOIN icms_priority pri ON (nvl(ticms.icms_cst, '-1') = pri.icms_code)
             WHERE
                     1 = 1
                 AND pri.priority_category = 'ICMS_CST'
         )
         --select * from tbl1;
         ,tbl2 AS  /* CST Code prioritization */
         (
             SELECT
                 tbl1.*,
                 DENSE_RANK()  --ROW_NUMBER()
                     OVER 
                     (
                         PARTITION BY
                             tbl1.uf_origem,
                             tbl1.uf_destino,
                             tbl1.mun_dest,
                           --tbl1.mun_orig,
                             tbl1.mat_ncm,
                             tbl1.mat_ex_tipi,
                             tbl1.cest,
                             tbl1.origem,
                             tbl1.destinacao,
                             tbl1.mat_origem
                         ORDER BY icms_cst_priority_value
                     ) AS priority_rank
             FROM tbl1
         )
         --select * from tbl2;
         SELECT DISTINCT
             --The transaction will be based on the following criteria:
             --    Jurisdiction Information: UF_ORIGEM, UF_DESTINO, MUN_ORIG, MUN_DEST
             --
             --    Category Information: MAT_NCM, MAT_EX_TIPI, CEST
             --
             --    Qualifier Category: ORIGEM (SellerCondQC), DESTINACAO (BuyerCondQC), MAT_ORIGEM (MaterialOriginQC)
             standard_hash  -- This will be used in the BRAZILICMS table to
             (              -- allow for joining to the TMP_ICMS_CONSOLIDATION_01 table.
                 nvl(icms_cst, '***NULL***')    ||
                 nvl(uf_origem, '***NULL***')   ||
                 nvl(uf_destino, '***NULL***')  ||
                 nvl(cest, '***NULL***')        ||
                 nvl(destinacao, '***NULL***')  ||
                 nvl(origem, '***NULL***')      ||
                 nvl(mun_dest, '***NULL***')    ||
               --nvl(mun_orig, '***NULL***')    ||
                 nvl(to_char(mat_origem), '-1') ||
                 nvl(to_char(mat_ncm), '-1')    ||
                 nvl(to_char(mat_ex_tipi), '-1')
             ) AS hash_str,
             icms_cst,
             priority_rank,
             icms_cst_priority_value,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
           --mun_orig,
             mat_origem,
             mat_ncm,
             mat_ex_tipi
         FROM tbl2
       --WHERE
       --    priority_rank = 1
         LOG ERRORS INTO err$tmp_icms_consolidation_01 REJECT LIMIT UNLIMITED;
 
         v_row_cnt := SQL%ROWCOUNT;        
         COMMIT;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- [' || v_row_cnt || '] rows INSERTed');
 
         SELECT
             COUNT(*)
         INTO
             v_row_cnt
         FROM
             err$tmp_icms_consolidation_01;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_01');
 
         pkg_db_util.create_object
         (
             ip_object_type => 'INDEX',
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_01',
             ip_sql         => q'[CREATE INDEX idx_tmp_icms_consolidation_01
 ON tmp_icms_consolidation_01
 (
     NVL(icms_cst, '-1'),
     mat_ncm,
     uf_origem,
     uf_destino,
     origem,
     destinacao,
     NVL(cest, '-1'),
     NVL(mun_dest, '-1'),
     NVL(mat_ex_tipi, -1),
     mat_origem
 )
 NOLOGGING
 TABLESPACE DMCDI_INDEX
 PCTFREE 5
 INITRANS 2
 MAXTRANS 255
 STORAGE
 (
     INITIAL     235995136
     NEXT        20480000
     PCTINCREASE 0
     MINEXTENTS  1
     MAXEXTENTS  1000
 )]'
         );        
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_tmp_icms_consolidation_01');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_01',
             ip_index_name      => 'IDX_TMP_ICMS_CONSOLIDATION_02',
             ip_column_list     => 'PRIORITY_RANK',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_logging_mode    => 'NOLOGGING',
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_tmp_icms_consolidation_02');
 
 ----------------------------------------------------------------
 -- Not needed unless IP_START_ID and IP_END_ID params are used.
 ----------------------------------------------------------------
 --        EXECUTE IMMEDIATE 'CREATE UNIQUE INDEX uidx_tmp_icms_consolidation_01
 --ON tmp_icms_consolidation_01(row_num)
 --TABLESPACE DMCDI_INDEX';
 --
 --        fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX uidx_tmp_icms_consolidation_01');
 --        COMMIT;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_01) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_tmp_icms_consolidation_01;
 
     PROCEDURE load_stats_table IS
         v_prefix_str varchar2(100) := 'load_stats_table: ';
         v_sql        varchar2(10000);
     Begin
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_stats_table) iS Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_01',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_02',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_03',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEXes');
 
         EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_stats';
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE');
 
         v_sql := q'[INSERT /*+ APPEND PARALLEL(6) NOLOGGING */ INTO tmp_icms_consolidation_stats
 (
     hash_str,
     icms_cst,
     uf_origem,
     uf_destino,
     cest,
     destinacao,
     origem,
     mun_dest,
   --mun_orig,      -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
     mat_origem,
     mat_ncm,
     mat_ex_tipi,
     row_cnt,
     c_icms_st_mva,
     c_icms_st_aliq,
     c_icms_ant_mva,
     c_icms_ant_aliq,
     icms_st_perc_fx_uniq_cnt,
     icms_st_mva_pos_uniq_cnt,
     icms_st_mva_neg_uniq_cnt,
     icms_st_mva_neut_uniq_cnt,
     icms_st_mva_aj_uniq_cnt,
     icms_st_mva_uniq_cnt,
     icms_st_aliq_uniq_cnt,
     icms_st_p_red_bc_uniq_cnt,
     icms_ufdest_aliq_id_uniq_cnt,
     icms_ufdest_p_red_bc_uniq_cnt,
     icms_ant_perc_fx_uniq_cnt,
     icms_ant_mva_aj_uniq_cnt,
     icms_ant_mva_uniq_cnt,
     icms_ant_aliq_uniq_cnt,
     icms_ant_p_redbc_uniq_cnt,
     icms_aliq_uniq_cnt,
     icms_p_red_bc_uniq_cnt
     --total_uniq_cnt
 )
 SELECT
     tmp.hash_str,
     tmp.icms_cst,
     tmp.uf_origem,
     tmp.uf_destino,
     tmp.cest,
     tmp.destinacao,
     tmp.origem,
     tmp.mun_dest,
   --tmp.mun_orig,  -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
     tmp.mat_origem,
     tmp.mat_ncm,
     tmp.mat_ex_tipi,
     COUNT(*) AS row_cnt,
   /*
   ** These COUNTs have been remnoved due to performance impact.
   */
   --COUNT(DISTINCT COALESCE(icms_st_mva_pos,  icms_st_mva_neg, icms_st_mva_neut, icms_st_mva_aj, icms_st_mva, -1)) AS c_icms_st_mva,    -- in spreadsheet, Column G (C_ICMS_ST_MVA)
   --COUNT(DISTINCT COALESCE(icms_st_perc_fx,  icms_st_aliq,  -1))                                                  AS c_icms_st_aliq,   -- in spreadsheet, Column H (C_ICMS_ST_ALIQ)
   --COUNT(DISTINCT COALESCE(icms_ant_mva_aj,  icms_ant_mva,  -1))                                                  AS c_icms_ant_mva,   -- in spreadsheet, Column L (C_ICMS_ANT_MVA)
   --COUNT(DISTINCT COALESCE(icms_ant_perc_fx, icms_ant_aliq, -1))                                                  AS c_icms_ant_aliq,  -- in spreadsheet, Column M (C_ICMS_ANT_ALIQ)
     -1 AS c_icms_st_mva,
     -1 AS c_icms_st_aliq,
     -1 AS c_icms_ant_mva,
     -1 AS c_icms_ant_aliq,
     COUNT(DISTINCT NVL(icms_st_perc_fx,      -1))     AS icms_st_perc_fx_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_pos,      -1))     AS icms_st_mva_pos_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_neg,      -1))     AS icms_st_mva_neg_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_neut,     -1))     AS icms_st_mva_neut_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_aj,       -1))     AS icms_st_mva_aj_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva,          -1))     AS icms_st_mva_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_aliq,         -1))     AS icms_st_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_p_red_bc,     -1))     AS icms_st_p_red_bc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ufdest_aliq_id,  -1))     AS icms_ufdest_aliq_id_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ufdest_p_red_bc, -1))     AS icms_ufdest_p_red_bc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_perc_fx,     -1))     AS icms_ant_perc_fx_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_mva_aj,      -1))     AS icms_ant_mva_aj_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_mva,         -1))     AS icms_ant_mva_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_aliq,        -1))     AS icms_ant_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_p_redbc,     -1))     AS icms_ant_p_redbc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_aliq,            -1))     AS icms_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_p_red_bc,        -1))     AS icms_p_red_bc_uniq_cnt
 FROM
     tmp_icms_consolidation_01 tmp,
     brazilsystaxicmscest_stage icms
 WHERE
         1=1
     AND tmp.priority_rank = 1
     AND nvl(icms.icms_cst, '-1')  = tmp.icms_cst
     AND icms.mat_ncm              = tmp.mat_ncm
     AND icms.uf_origem            = tmp.uf_origem
     AND icms.uf_destino           = tmp.uf_destino
     AND icms.origem               = tmp.origem
     AND icms.destinacao           = tmp.destinacao
     AND nvl(icms.cest, '-1')      = nvl(tmp.cest, '-1')
     AND nvl(icms.mun_dest, '-1')  = nvl(tmp.mun_dest, '-1')
   --AND nvl(icms.mun_orig, '-1')  = nvl(tmp.mun_orig, '-1')
     AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
     AND icms.mat_origem           = tmp.mat_origem
 GROUP BY
     hash_str,
     tmp.icms_cst,
     tmp.mat_ncm,
     tmp.uf_origem,
     tmp.uf_destino,
     tmp.destinacao,
     tmp.cest,
     tmp.mun_dest,
   --tmp.mun_orig,
     tmp.mat_ex_tipi,
     tmp.origem,
     tmp.mat_origem
 ]';
 
         EXECUTE IMMEDIATE v_sql;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO tmp_icms_consolidation_stats');
 
         pkg_db_util.create_object
         (
             ip_object_type => 'INDEX',
             ip_object_name => 'idx_icms_consol_stats_01',
             ip_sql         => q'[CREATE INDEX idx_icms_consol_stats_01
 ON tmp_icms_consolidation_stats
 (
     NVL(icms_cst, '-1'),
     mat_ncm,
     uf_origem,
     uf_destino,
     origem,
     destinacao,
     NVL(cest, '-1'),
     NVL(mun_dest, '-1'),
     NVL(mat_ex_tipi, -1),
     mat_origem
 )
 NOLOGGING
 TABLESPACE DMCDI_INDEX
 PCTFREE 5
 INITRANS 2
 MAXTRANS 255
 STORAGE
 (
     INITIAL     235995136
     NEXT        20480000
     PCTINCREASE 0
     MINEXTENTS  1
     MAXEXTENTS  1000
 )]'
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_01');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_STATS',
             ip_index_name      => 'IDX_ICMS_CONSOL_STATS_02',
             ip_column_list     => 'ROW_CNT',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_logging_mode    => 'NOLOGGING',
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_02');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_STATS',
             ip_index_name      => 'IDX_ICMS_CONSOL_STATS_03',
             ip_column_list     => 'HASH_STR',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_03');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_stats_table) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_stats_table;
 
     PROCEDURE load_tmp_icms_consolidation_02
     (
         ip_load_fpip_consolidate_ind   IN VARCHAR2 DEFAULT 'Y',
         ip_load_uniq_cnt_all_lte_1_ind IN VARCHAR2 DEFAULT 'Y',
         ip_truncate_ind                IN VARCHAR2 DEFAULT 'Y',
         ip_start_id                    IN PLS_INTEGER DEFAULT 1,
         ip_end_id                      IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     IS
         v_prefix_str VARCHAR2(100) := 'load_tmp_icms_consolidation_02[' || ip_start_id || ', ' || ip_end_id || ']: ';
 
         v_load_fpip_consolidate_flg   BOOLEAN;
         v_load_uniq_cnt_all_lte_1_flg BOOLEAN;
         v_truncate_flg                BOOLEAN;
 
         PROCEDURE load_fpip_consolidate IS
             v_return  INTEGER;
             v_row_cnt INTEGER := 0;
 
             v_prefix_str VARCHAR2(100) := '-- load_fpip_consolidate: ';
         BEGIN
             /*
             ** Make sure that the cursor for this query does NOT get pinned in the shared pool.
             ** This SHOULD help with the situation where if there is a change in the ICMS_PRIORITY table,
             ** the changes will always be incorporated with the execution of this function.
             */
             v_return := f_invalidate_object (USER, 'FMAC_ICMS_MAX_RATE_SQL', 'FUNCTION');
             v_return := f_invalidate_object (USER, 'FMAC_GEN_BRAZILICMS_DATA_SQL', 'FUNCTION');
 
             INSERT /*+ APPEND*/ INTO tmp_icms_consolidation_02 (row_id, hash_str, keep_ind, winning_column_name, winning_master_tax_rate)
             SELECT distinct
                 row_id, hash_str, keep_ind, winning_column_name, winning_master_tax_rate
             FROM
                 TABLE
                 (
                     pkg_icms_consolidation.fpip_consolidate(ip_start_id, ip_end_id)
                 )
             LOG ERRORS INTO err$tmp_icms_consolidation_02 REJECT LIMIT UNLIMITED;
 
             v_row_cnt := SQL%ROWCOUNT;        
             COMMIT;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows INSERTed');
 
             SELECT
                 COUNT(*)
             INTO
                 v_row_cnt
             FROM
                 err$tmp_icms_consolidation_02;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_02');
         END load_fpip_consolidate;
 
         PROCEDURE load_uniq_cnt_all_lte_1 IS
             v_row_cnt    INTEGER := 0;
             v_prefix_str VARCHAR2(100) := '-- load_uniq_cnt_all_lte_1: ';
         BEGIN
             INSERT /*+ APPEND */ INTO tmp_icms_consolidation_02 (row_id, hash_str, keep_ind)
             WITH tbl AS
             (
                 SELECT
                     hash_str,
                     icms_cst,
                     mat_ncm,
                     uf_origem,
                     uf_destino,
                     origem,
                     destinacao,
                     cest,
                     mun_dest,
                   --mun_orig,
                     mat_ex_tipi,
                     mat_origem,
                     row_cnt,
                     icms_st_mva_pos_uniq_cnt,
                     icms_st_mva_neg_uniq_cnt,
                     icms_st_mva_neut_uniq_cnt,
                     icms_st_mva_aj_uniq_cnt,
                     icms_st_mva_uniq_cnt,
                     icms_st_aliq_uniq_cnt,
                     icms_st_p_red_bc_uniq_cnt,
                     icms_ufdest_aliq_id_uniq_cnt,
                     icms_ufdest_p_red_bc_uniq_cnt,
                     icms_ant_mva_aj_uniq_cnt,
                     icms_ant_mva_uniq_cnt,
                     icms_ant_aliq_uniq_cnt,
                     icms_ant_p_redbc_uniq_cnt        
                 FROM
                     tmp_icms_consolidation_stats tmp
                 WHERE
                     NOT EXISTS
                     (
                         SELECT NULL
                         FROM
                             tmp_icms_consolidation_02
                         WHERE
                             hash_str = tmp.hash_str
                     )
                     AND tmp.row_cnt >= 2
                     AND
                     (
                         tmp.icms_st_mva_pos_uniq_cnt      <= 1 AND
                         tmp.icms_st_mva_neg_uniq_cnt      <= 1 AND
                         tmp.icms_st_mva_neut_uniq_cnt     <= 1 AND
                         tmp.icms_st_mva_aj_uniq_cnt       <= 1 AND
                         tmp.icms_st_mva_uniq_cnt          <= 1 AND
                         tmp.icms_st_aliq_uniq_cnt         <= 1 AND
                         tmp.icms_st_p_red_bc_uniq_cnt     <= 1 AND
                         tmp.icms_ufdest_aliq_id_uniq_cnt  <= 1 AND
                         tmp.icms_ufdest_p_red_bc_uniq_cnt <= 1 AND
                         tmp.icms_ant_mva_aj_uniq_cnt      <= 1 AND
                         tmp.icms_ant_mva_uniq_cnt         <= 1 AND
                         tmp.icms_ant_aliq_uniq_cnt        <= 1 AND
                         tmp.icms_ant_p_redbc_uniq_cnt     <= 1
                     )
             )
             --select * from tbl;
             ,tbl2 as
             (
                 SELECT
                     tmp.hash_str,
                     icms.rowid as row_id,
                     icms.mun_orig,
                     icms.icms_aliq,
                     icms.icms_st_aliq,
                     icms.icms_ant_aliq,
                     icms.icms_st_mva,
                     icms.icms_st_mva_aj,
                     icms.icms_ant_mva,
                     icms.icms_ant_mva_aj,
                     icms.icms_ufdest_aliq_id,
                     icms.icms_st_p_red_bc,
                     icms.icms_ant_p_redbc,
                     icms.icms_ufdest_p_red_bc,
                     icms.icms_st_mva_pos,
                     icms.icms_st_mva_neg,
                     icms.icms_st_mva_neut,
                     icms.ipi_aliq,
                     icms.icms_fcp,
                     icms.icms_st_fcp,
                     icms.icms_p_dif,
                     icms.icms_ant_fcp,
                     icms.icms_ufdest_fcp,
                     icms.icms_ufdest_cst,
                     icms.icms_p_red_bc,
                     icms.cod_natop,
                     icms.cest_desc,
                     icms.icms_vig_de,
                     icms.icms_vig_ate,
                     icms.icms_st_vig_de,
                     icms.icms_st_vig_ate,
                     icms.icms_ufdest_vig_de,
                     icms.icms_ufdest_vig_ate,
                     icms.icms_ant_vig_de,
                     icms.icms_ant_vig_ate,
                     icms.ent_sai,
                     icms.icms_aliq_deson,
                     icms.icms_ant_enc_tr,
                     icms.icms_bc_comp_fcp,
                     icms.icms_ant_bc_comp_fcp,
                     icms.icms_st_bc_comp_fcp,
                     icms.icms_ufdest_bc_comp_fcp,
                     icms.icms_mot_deson,
                     icms.packagetotal,
                     icms.icms_st_perc_fx,
                     icms.icms_ant_perc_fx,
                     icms.cnae,
                     icms.fullncm,
                     icms.commcodecategoryid,
                     icms.cceffdate,
                     icms.icms_gene
                 FROM
                     tbl tmp,
                     brazilsystaxicmscest_stage icms
                 WHERE
             --        tmp.row_cnt >= 2 and
             --        (
             --            tmp.icms_st_mva_pos_uniq_cnt      <= 1 AND
             --            tmp.icms_st_mva_neg_uniq_cnt      <= 1 AND
             --            tmp.icms_st_mva_neut_uniq_cnt     <= 1 AND
             --            tmp.icms_st_mva_aj_uniq_cnt       <= 1 AND
             --            tmp.icms_st_mva_uniq_cnt          <= 1 AND
             --            tmp.icms_st_aliq_uniq_cnt         <= 1 AND
             --            tmp.icms_st_p_red_bc_uniq_cnt     <= 1 AND
             --            tmp.icms_ufdest_aliq_id_uniq_cnt  <= 1 AND
             --            tmp.icms_ufdest_p_red_bc_uniq_cnt <= 1 AND
             --            tmp.icms_ant_mva_aj_uniq_cnt      <= 1 AND
             --            tmp.icms_ant_mva_uniq_cnt         <= 1 AND
             --            tmp.icms_ant_aliq_uniq_cnt        <= 1 AND
             --            tmp.icms_ant_p_redbc_uniq_cnt     <= 1
             --        )
                         nvl(icms.icms_cst, '-1') = nvl(tmp.icms_cst, '-1')
                     AND icms.mat_ncm = tmp.mat_ncm
                     AND icms.uf_origem = tmp.uf_origem
                     AND icms.uf_destino = tmp.uf_destino
                     AND icms.origem = tmp.origem
                     AND icms.destinacao = tmp.destinacao
                     AND nvl(icms.cest, '-1') = nvl(tmp.cest, '-1')
                     AND nvl(icms.mun_dest, '-1') = nvl(tmp.mun_dest, '-1')
                   --AND nvl(icms.mun_orig, '-1') = nvl(tmp.mun_orig, '-1')
                     AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
                     AND icms.mat_origem = tmp.mat_origem
             )
             --select * from tbl2;
             ,tbl3 as
             (
                 SELECT
                     row_number() OVER(PARTITION BY hash_str ORDER BY hash_str) AS row_num,
                     hash_str,
                     row_id,
                     mun_orig,
                     icms_aliq,
                     icms_st_aliq,
                     icms_ant_aliq,
                     icms_st_mva,
                     icms_st_mva_aj,
                     icms_ant_mva,
                     icms_ant_mva_aj,
                     icms_ufdest_aliq_id,
                     icms_st_p_red_bc,
                     icms_ant_p_redbc,
                     icms_ufdest_p_red_bc,
                     icms_st_mva_pos,
                     icms_st_mva_neg,
                     icms_st_mva_neut,
                     ipi_aliq,
                     icms_fcp,
                     icms_st_fcp,
                     icms_p_dif,
                     icms_ant_fcp,
                     icms_ufdest_fcp,
                     icms_ufdest_cst,
                     icms_p_red_bc,
                     cod_natop,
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
                     icms_aliq_deson,
                     icms_ant_enc_tr,
                     icms_bc_comp_fcp,
                     icms_ant_bc_comp_fcp,
                     icms_st_bc_comp_fcp,
                     icms_ufdest_bc_comp_fcp,
                     icms_mot_deson,
                     packagetotal,
                     icms_st_perc_fx,
                     icms_ant_perc_fx,
                     cnae,
                     fullncm,
                     commcodecategoryid,
                     cceffdate,
                     icms_gene
                 FROM tbl2
             )
             SELECT
                 row_id, hash_str, CASE WHEN row_num = 1 THEN 'Y' ELSE 'N' END AS keep_ind
             FROM tbl3
             LOG ERRORS INTO err$tmp_icms_consolidation_02 REJECT LIMIT UNLIMITED;
 
 -- Use WHERE of you only want the "winners" (KEEP_IND = 'Y')
 --            WHERE
 --                row_num = 1;
 
             v_row_cnt := SQL%ROWCOUNT;        
             COMMIT;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows INSERTed');
 
             SELECT
                 COUNT(*)
             INTO
                 v_row_cnt
             FROM
                 err$tmp_icms_consolidation_02;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_02');
         END load_uniq_cnt_all_lte_1;
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_02) Is Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_load_fpip_consolidate_ind: '   || ip_load_fpip_consolidate_ind);
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_load_uniq_cnt_all_lte_1_ind: ' || ip_load_uniq_cnt_all_lte_1_ind);
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_truncate_ind: ' || ip_truncate_ind);
 
         v_load_fpip_consolidate_flg :=
             CASE UPPER(ip_load_fpip_consolidate_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         v_load_uniq_cnt_all_lte_1_flg :=
             CASE UPPER(ip_load_uniq_cnt_all_lte_1_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         v_truncate_flg :=
             CASE UPPER(ip_truncate_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         IF (v_truncate_flg) THEN
             EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_02';
             EXECUTE IMMEDIATE 'TRUNCATE TABLE err$tmp_icms_consolidation_02';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE');
         END IF;
 
         IF (v_load_fpip_consolidate_flg) THEN
             load_fpip_consolidate;
         END IF;
 
         IF (v_load_uniq_cnt_all_lte_1_flg) THEN
             load_uniq_cnt_all_lte_1;
         END IF;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_02) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_tmp_icms_consolidation_02;
 
     PROCEDURE refresh_mvs IS
         v_ins_cnt    PLS_INTEGER;
 
         v_index_name VARCHAR2(50);
         v_mv_name    VARCHAR2(30);
 
         v_prefix_str VARCHAR2(100) := 'refresh_mvs: ';
 
         PROCEDURE do_insert_01(op_ins_cnt OUT PLS_INTEGER) IS
         BEGIN
             INSERT /*+ APPEND */ INTO mv_brazilsystaxicms_final
             (
                 row_id,
                 keep_ind,
                 hash_str,
                 uf_origem,
                 uf_destino,
                 icms_aliq,
                 origem,
                 mat_origem,
                 destinacao,
                 mat_ncm,
                 mat_ex_tipi,
                 cest,
                 icms_cst,
                 mun_dest,
                 mun_orig,
                 icms_st_mva_pos,
                 icms_st_mva_neg,
                 icms_st_mva_neut,
                 icms_st_mva_aj,
                 icms_st_mva,
                 icms_st_aliq,
                 icms_st_p_red_bc,
                 icms_ufdest_aliq_id,
                 icms_ufdest_p_red_bc,
                 icms_ant_mva_aj,
                 icms_ant_mva,
                 icms_ant_aliq,
                 icms_ant_p_redbc,
                 ipi_aliq,
                 icms_fcp,
                 icms_st_fcp,
                 icms_p_dif,
                 icms_ant_fcp,
                 icms_ufdest_fcp,
                 icms_ufdest_cst,
                 icms_p_red_bc,
                 cod_natop,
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
                 icms_aliq_deson,
                 icms_ant_enc_tr,
                 icms_bc_comp_fcp,
                 icms_ant_bc_comp_fcp,
                 icms_st_bc_comp_fcp,
                 icms_ufdest_bc_comp_fcp,
                 icms_mot_deson,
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
             SELECT /*+ PARALLEL(6) */
                 tmp.row_id,
                 tmp.keep_ind,
                 tmp.hash_str,    
                 icms.uf_origem,
                 icms.uf_destino,
                 icms.icms_aliq,
                 icms.origem,
                 icms.mat_origem,
                 icms.destinacao,
                 icms.mat_ncm,
                 icms.mat_ex_tipi,
                 icms.cest,
                 icms.icms_cst,
                 icms.mun_dest,
                 icms.mun_orig,
                 icms.icms_st_mva_pos,
                 icms.icms_st_mva_neg,
                 icms.icms_st_mva_neut,
                 icms.icms_st_mva_aj,
                 icms.icms_st_mva,
                 icms.icms_st_aliq,
                 icms.icms_st_p_red_bc,
                 icms.icms_ufdest_aliq_id,
                 icms.icms_ufdest_p_red_bc,
                 icms.icms_ant_mva_aj,
                 icms.icms_ant_mva,
                 icms.icms_ant_aliq,
                 icms.icms_ant_p_redbc,
                 icms.ipi_aliq,
                 icms.icms_fcp,
                 icms.icms_st_fcp,
                 icms.icms_p_dif,
                 icms.icms_ant_fcp,
                 icms.icms_ufdest_fcp,
                 icms.icms_ufdest_cst,
                 icms.icms_p_red_bc,
                 icms.cod_natop,
                 icms.cest_desc,
                 icms.icms_vig_de,
                 icms.icms_vig_ate,
                 icms.icms_st_vig_de,
                 icms.icms_st_vig_ate,
                 icms.icms_ufdest_vig_de,
                 icms.icms_ufdest_vig_ate,
                 icms.icms_ant_vig_de,
                 icms.icms_ant_vig_ate,
                 icms.ent_sai,
                 icms.icms_aliq_deson,
                 icms.icms_ant_enc_tr,
                 icms.icms_bc_comp_fcp,
                 icms.icms_ant_bc_comp_fcp,
                 icms.icms_st_bc_comp_fcp,
                 icms.icms_ufdest_bc_comp_fcp,
                 icms.icms_mot_deson,
                 icms.packagetotal,
                 icms.icms_st_perc_fx,
                 icms.icms_ant_perc_fx,
                 icms.cnae,
                 icms.fullncm,
                 icms.commcodecategoryid,
                 icms.cceffdate,
                 icms.icms_gene,
                 icms.icms_dif_aliq_nc,
                 icms.ICMS_INF_ADIC
             FROM
                 brazilsystaxicmscest_stage icms,
                 tmp_icms_consolidation_02  tmp
             WHERE
                 --tmp.keep_ind = 'Y' AND
                 --rownum < 2 and
                 icms.rowid = tmp.row_id;
 
             op_ins_cnt := SQL%ROWCOUNT;
 
             COMMIT;
         END do_insert_01;
 
         PROCEDURE do_insert_02(op_ins_cnt OUT PLS_INTEGER) IS
         BEGIN
             INSERT /*+ PARALLEL(4) */ INTO mv_brazilsystaxicms_final
             (
                 row_id,
                 keep_ind,
                 hash_str,
                 uf_origem,
                 uf_destino,
                 icms_aliq,
                 origem,
                 mat_origem,
                 destinacao,
                 mat_ncm,
                 mat_ex_tipi,
                 cest,
                 icms_cst,
                 mun_dest,
                 mun_orig,
                 icms_st_mva_pos,
                 icms_st_mva_neg,
                 icms_st_mva_neut,
                 icms_st_mva_aj,
                 icms_st_mva,
                 icms_st_aliq,
                 icms_st_p_red_bc,
                 icms_ufdest_aliq_id,
                 icms_ufdest_p_red_bc,
                 icms_ant_mva_aj,
                 icms_ant_mva,
                 icms_ant_aliq,
                 icms_ant_p_redbc,
                 ipi_aliq,
                 icms_fcp,
                 icms_st_fcp,
                 icms_p_dif,
                 icms_ant_fcp,
                 icms_ufdest_fcp,
                 icms_ufdest_cst,
                 icms_p_red_bc,
                 cod_natop,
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
                 icms_aliq_deson,
                 icms_ant_enc_tr,
                 icms_bc_comp_fcp,
                 icms_ant_bc_comp_fcp,
                 icms_st_bc_comp_fcp,
                 icms_ufdest_bc_comp_fcp,
                 icms_mot_deson,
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
             SELECT /*+ PARALLEL(4) INDEX(tmp idx_icms_consol_stats_02) */
                 rowidtochar(icms.rowid) as row_id,
                 'Y' as keep_ind,
                 tmp.hash_str,
                 icms.uf_origem,
                 icms.uf_destino,
                 icms.icms_aliq,
                 icms.origem,
                 icms.mat_origem,
                 icms.destinacao,
                 icms.mat_ncm,
                 icms.mat_ex_tipi,
                 icms.cest,
                 icms.icms_cst,
                 icms.mun_dest,
                 icms.mun_orig,
                 icms.icms_st_mva_pos,
                 icms.icms_st_mva_neg,
                 icms.icms_st_mva_neut,
                 icms.icms_st_mva_aj,
                 icms.icms_st_mva,
                 icms.icms_st_aliq,
                 icms.icms_st_p_red_bc,
                 icms.icms_ufdest_aliq_id,
                 icms.icms_ufdest_p_red_bc,
                 icms.icms_ant_mva_aj,
                 icms.icms_ant_mva,
                 icms.icms_ant_aliq,
                 icms.icms_ant_p_redbc,
                 icms.ipi_aliq,
                 icms.icms_fcp,
                 icms.icms_st_fcp,
                 icms.icms_p_dif,
                 icms.icms_ant_fcp,
                 icms.icms_ufdest_fcp,
                 icms.icms_ufdest_cst,
                 icms.icms_p_red_bc,
                 icms.cod_natop,
                 icms.cest_desc,
                 icms.icms_vig_de,
                 icms.icms_vig_ate,
                 icms.icms_st_vig_de,
                 icms.icms_st_vig_ate,
                 icms.icms_ufdest_vig_de,
                 icms.icms_ufdest_vig_ate,
                 icms.icms_ant_vig_de,
                 icms.icms_ant_vig_ate,
                 icms.ent_sai,
                 icms.icms_aliq_deson,
                 icms.icms_ant_enc_tr,
                 icms.icms_bc_comp_fcp,
                 icms.icms_ant_bc_comp_fcp,
                 icms.icms_st_bc_comp_fcp,
                 icms.icms_ufdest_bc_comp_fcp,
                 icms.icms_mot_deson,
                 icms.packagetotal,
                 icms.icms_st_perc_fx,
                 icms.icms_ant_perc_fx,
                 icms.cnae,
                 icms.fullncm,
                 icms.commcodecategoryid,
                 icms.cceffdate,
                 icms.icms_gene,
                 icms.icms_dif_aliq_nc,
                 icms.ICMS_INF_ADIC
             FROM
                 tmp_icms_consolidation_stats tmp,
                 brazilsystaxicmscest_stage   icms
             WHERE
                     tmp.row_cnt = 1
                 AND nvl(icms.icms_cst, '-1') = nvl(tmp.icms_cst, '-1')
                 AND icms.mat_ncm = tmp.mat_ncm
                 AND icms.uf_origem = tmp.uf_origem
                 AND icms.uf_destino = tmp.uf_destino
                 AND icms.origem = tmp.origem
                 AND icms.destinacao = tmp.destinacao
                 AND nvl(icms.cest, '-1') = nvl(tmp.cest, '-1')
                 AND nvl(icms.mun_dest, '-1') = nvl(tmp.mun_dest, '-1')
                 AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
                 AND icms.mat_origem = tmp.mat_origem;
 
             op_ins_cnt := SQL%ROWCOUNT;
 
             COMMIT;
         END do_insert_02;
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (refresh_mvs) Is Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         $IF $$test_flg $THEN
             v_mv_name := 'MV_BRAZILSYSTAXICMS_FINAL_TEST';
         $ELSE
             v_mv_name := 'MV_BRAZILSYSTAXICMS_FINAL';
         $END
 
         v_index_name := 'idx_' || lower(v_mv_name) || '_01';
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => v_index_name,
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEX (' || v_index_name || ')');
 
         v_index_name := 'idx_' || lower(v_mv_name) || '_02';
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => v_index_name,
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEX (' || v_index_name || ')');
 
 /*
 -------------------------------------------
 -- Carl V Singer 2024-07-08 @15:00       --
 -------------------------------------------
 -- Mat. view MV_BRAZILSYSTAXICMS_FINAL has been converted into a regualar table in order to (try to) avoid
 -- the following error:
 --
 --    ORA-12008: error in materialized view or zonemap refresh path
 --     |
 --     +--> ORA-01652: unable to extend temp segment by 128 in tablespace TEMP
 --
 -- It has not been determined why this problem is occurring other than the possibility
 -- that more rows are having to be processed (BRAZILSYSTAXRULES now has more than 300M rows).
 */
 
         pkg_db_util.do_sql (ip_sql => 'TRUNCATE TABLE mv_brazilsystaxicms_final');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE mv_brazilsystaxicms_final');
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO mv_brazilsystaxicms_final (MULTIPLE ROWS)');
 
         do_insert_01(op_ins_cnt => v_ins_cnt);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- [' || v_ins_cnt || '] rows inserted');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO mv_brazilsystaxicms_final (SINGLE ROW)');
 
         do_insert_02(op_ins_cnt => v_ins_cnt);
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- [' || v_ins_cnt || '] rows inserted');
 
 --        dbms_mview.refresh
 --        (
 --            list           => v_mv_name, 
 --            method         => 'C',
 --            atomic_refresh => FALSE
 --        );
 --
 --        fn_insert_message_02(in_messagetext => v_prefix_str || '-- MV REFRESH (' || v_mv_name || ')');
 
 -------------------------------------------
 -- Carl V Singer 2024-07-08 @15:00 (END) --
 -------------------------------------------
 
         <<create_index_01>>
         BEGIN
             EXECUTE IMMEDIATE 'CREATE BITMAP INDEX idx_' || lower(v_mv_name) || '_01 ON ' || lower(v_mv_name) || ' (keep_ind) TABLESPACE DMCDI_INDEX';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX');
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END create_index_01;
 
         <<create_index_02>>
         BEGIN
             EXECUTE IMMEDIATE 'CREATE INDEX idx_' || lower(v_mv_name) || '_02 ON ' || lower(v_mv_name) || ' (hash_str) TABLESPACE DMCDI_INDEX';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX');
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END create_index_02;
 
         <<gen_stats>>
         BEGIN
             dbms_stats.gather_table_stats(ownname => USER, tabname => v_mv_name, cascade => TRUE);
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END gen_stats;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- GATHER STATS');
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process Has ended (eom)');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (refresh_mvs) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END refresh_mvs;
 
     PROCEDURE toggle_debug
     (
         ip_debug_flg IN BOOLEAN DEFAULT FALSE,
         ip_query_str IN CLOB    DEFAULT NULL
     )
     IS
         v_return INTEGER;
     BEGIN
         IF (ip_debug_flg AND (ip_query_str IS NOT NULL)) THEN
             BEGIN
                 INSERT INTO tmp_clob_store
                 (
                     store_name,
                     store_contents
                 )
                 VALUES
                 (
                     'icms_consolidate_query',
                     ip_query_str
                 );
             EXCEPTION
             WHEN DUP_VAL_ON_INDEX THEN
                 UPDATE tmp_clob_store SET
                     store_contents = ip_query_str
                 WHERE
                     store_name = 'icms_consolidate_query';
             END;
 
             COMMIT;
         ELSIF (ip_debug_flg AND (ip_query_str IS NULL)) THEN
             raise_application_error(-20000, 'Must provide a query string when entering DBEUG mode');
         ELSE
             DELETE FROM tmp_clob_store
             WHERE
                 store_name = 'icms_consolidate_query';
 
             COMMIT;
         END IF;
 
         /*
         ** Make sure that the cursor for the query for ICMS tax rule consolidation does NOT get pinned in the shared pool.
         **
         ** This SHOULD help with the situation where if there is a change in the ICMS_PRIORITY table,
         ** the changes will always be incorporated with the execution of this function.
         */
         v_return := f_invalidate_object (USER, 'FMAC_ICMS_MAX_RATE_SQL', 'FUNCTION');
         v_return := f_invalidate_object (USER, 'FMAC_GEN_BRAZILICMS_DATA_SQL', 'FUNCTION');
     END toggle_debug;
 END pkg_icms_consolidation; create or replace PACKAGE               "PKG_ICMS_CONSOLIDATION" AS
      C_MAX_PLS_INTEGER CONSTANT PLS_INTEGER := 2147483647;
 
    --TYPE typ_brazilicms IS TABLE OF stg_brazilicms%ROWTYPE;
 
    --TYPE typ_tmp_rc IS REF CURSOR RETURN vw_icms_consolidation_01%ROWTYPE;
 
      FUNCTION fpip_consolidate
      (
          ip_start_id   IN INTEGER  DEFAULT 0,
          ip_end_id     IN INTEGER  DEFAULT 0 --,
        --ip_query_name IN VARCHAR2 DEFAULT NULL
      )
      RETURN typ_brazilicms_keep_list
      PIPELINED;
 
      FUNCTION fpip_gen_brazilicms_data
      (
          ip_start_id   IN PLS_INTEGER DEFAULT 1,
          ip_end_id     IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER --,
        --ip_query_name IN VARCHAR2 DEFAULT NULL
      )
      RETURN typ_brazilicms_list PIPELINED;
 
      PROCEDURE load_stats_table;
 
      PROCEDURE load_tmp_icms_consolidation_01
      (
          ip_start_id IN PLS_INTEGER DEFAULT 1,
          ip_end_id   IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER  -- max value
      );
 
      PROCEDURE load_tmp_icms_consolidation_02
      (
          ip_load_fpip_consolidate_ind   IN VARCHAR2 DEFAULT 'Y',
          ip_load_uniq_cnt_all_lte_1_ind IN VARCHAR2 DEFAULT 'Y',
          ip_truncate_ind                IN VARCHAR2 DEFAULT 'Y',
          ip_start_id                    IN PLS_INTEGER DEFAULT 1,
          ip_end_id                      IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
      );
 
      PROCEDURE refresh_mvs;
 
      PROCEDURE toggle_debug
      (
          ip_debug_flg IN BOOLEAN DEFAULT FALSE,
          ip_query_str IN CLOB    DEFAULT NULL
      );
  END pkg_icms_consolidation; 
  /
  
  
 create or replace PACKAGE BODY "PKG_ICMS_CONSOLIDATION" AS
     PROCEDURE put_line
     (
         ip_scope    IN VARCHAR2,
         ip_line_num IN INTEGER,
         ip_str      IN VARCHAR2,
         ip_type     IN VARCHAR2 := 'DEBUG'
     )
     IS
         v_str VARCHAR2(4000);
     BEGIN
         v_str := ip_scope || '[' || ip_line_num || '] ' || ip_str;
 
         $IF $$logger_flg $THEN
             IF (upper(ip_type) = 'ERROR') THEN
                 logger.log_error
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             ELSIF (upper(ip_type) = 'INFO') THEN
                 logger.log_info
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             ELSE  -- default DEBUG
                 logger.log
                 (
                      p_text  => v_str
                     ,p_scope => ip_scope
                 );
             END IF;
         $ELSE
             dbms_output.put_line(v_str);
         $END
     END put_line;
 
     PROCEDURE send_email (ip_subject_text IN VARCHAR2) IS
         v_prefix_str VARCHAR2(100) := 'send_email: ';
     BEGIN
         NULL;
 
 --        utl_mail.send
 --        (
 --            mime_type  => 'text/html',
 --            sender     => 'ICMS_TaxRule_Consolidation_DO_NOT_REPLY@VertexInc.com',
 --            recipients => 'OSeriesDataManagerGroup@vertexinc.com',
 --            subject    => ip_subject_text,
 --            message    => NULL
 --        );    
     EXCEPTION
     WHEN OTHERS THEN
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
     END send_email;
 
     FUNCTION fpip_consolidate
     (
         ip_start_id IN INTEGER  DEFAULT 0,
         ip_end_id   IN INTEGER  DEFAULT 0
     )
     RETURN typ_brazilicms_keep_list
     PIPELINED
     IS
         CURSOR c_brazilicms (cp_start_id IN INTEGER := 1, cp_end_id IN INTEGER := 1) IS
         WITH tbl AS
         (
             SELECT
               --(SELECT COUNT(*) FROM TABLE(tbl.brazilicms_data)) AS nt_row_cnt,
                 tbl.*
             FROM
                 TABLE(pkg_icms_consolidation.fpip_gen_brazilicms_data(cp_start_id, cp_end_id)) tbl
             ORDER BY
                 hash_str
         )
         SELECT
             hash_str,
             uf_origem,
             uf_destino,
             origem,
             mat_origem,
             destinacao,
             mat_ncm,
             mat_ex_tipi,
             cest,
             icms_cst,
             mun_dest,
           --mun_orig,
             brazilicms_data
         FROM
             tbl;
 
         TYPE typ_brazilicms_arr IS TABLE OF c_brazilicms%ROWTYPE;
         t_tmp_rows typ_brazilicms_arr;
 
         TYPE typ_row_id_list IS TABLE OF VARCHAR2(30) INDEX BY BINARY_INTEGER;
 
         t_loser_row_id  typ_vc2_list;
         t_result_row_id typ_vc2_list;
         t_source_row_id typ_vc2_list;
         t_winner_row_id typ_vc2_list;
         t_winner_column typ_vc2_list;
         t_winner_rate   typ_num_list;
 
         t_brazilicms typ_brazilicms_nt;
 
         v_rtn_name         VARCHAR2(30) := 'FPIP_CONSOLIDATE';
         v_str              VARCHAR2(1000);
 
         v_max_pipe_cnt INTEGER;
         v_pipe_cnt     INTEGER;
 
         PROCEDURE get_winner 
         (
             ipt_brazilicms   IN typ_brazilicms_nt,
             opt_row_id      OUT NOCOPY typ_vc2_list,
             opt_column_name OUT NOCOPY typ_vc2_list,
             opt_winner_rate OUT NOCOPY typ_num_list
         )
         IS
             v_json VARCHAR2(4000);
 
             v_rtn_name VARCHAR2(30) := 'GET_WINNER';
         BEGIN
 --            $IF $$timing_flg $THEN
 --            put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
 --            $END
 
             WITH tbl AS
             (
                 SELECT *
                 FROM
                     TABLE(ipt_brazilicms)
             )
             SELECT
                 guid,
                 'DEPRECATED' as icms_consolidation_column,
                 taxrate_master_final
             BULK COLLECT INTO
                 opt_row_id, opt_column_name, opt_winner_rate
             FROM
                 fmac_icms_max_rate_sql(tbl) icmsrate
           WHERE
               row_num = 1;
 --            ORDER BY
 --                rnk;
 
             $IF $$debug_flg $THEN
             FOR r_item IN
             (
                 SELECT
                     guid,
                     json_serialize
                     (
                         json_object
                         (
                             icms_st_mva,
                             icms_st_mva_pos,
                             icms_st_mva_neg,
                             icms_st_mva_neut,
                             icms_st_mva_aj,
                             icms_st_perc_fx,
                             icms_st_aliq,
                             icms_st_p_red_bc,
                             icms_ufdest_aliq_id,
                             icms_ufdest_p_red_bc,
                             icms_ant_mva,
                             icms_ant_mva_aj,
                             icms_ant_perc_fx,
                             icms_ant_aliq,
                             icms_ant_p_redbc,
                             icms_aliq,
                             icms_p_red_bc
                         )
                         pretty
                     ) as json                
                 FROM
                     TABLE(ipt_brazilicms)            
             )
             LOOP
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || r_item.guid || '] json: ' || chr(10) || r_item.json);
             END LOOP;
 
             FOR r_item IN
             (
                 WITH tbl AS
                 (
                     SELECT *
                     FROM
                         TABLE(ipt_brazilicms)
                 )
                 SELECT
                     guid,
                     'DEPRECATED' as icms_consolidation_column,
                     taxrate_master_final
                 FROM
                     fmac_icms_max_rate_sql(tbl) icmsrate
               WHERE
                   row_num = 1
             )
             LOOP
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || r_item.guid || ']taxrate_master_final: ' || r_item.taxrate_master_final);
             END LOOP;
 
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '     opt_row_id.COUNT: ' || opt_row_id.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_column_name.COUNT: ' || opt_column_name.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_winner_rate.COUNT: ' || opt_winner_rate.COUNT);
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '     opt_row_id[1]: ' || opt_row_id(opt_row_id.FIRST));
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_column_name[1]: ' || opt_column_name(opt_column_name.FIRST));
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'opt_winner_rate[1]: ' || opt_winner_rate(opt_column_name.FIRST));
             $END
 
 --            $IF $$timing_flg $THEN
 --            put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
 --            $END
         END get_winner;
     BEGIN
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
         $END
 
         OPEN c_brazilicms (ip_start_id, ip_end_id);
 
         if (ip_end_id > ip_start_id) then
             v_max_pipe_cnt := (ip_end_id - ip_start_id) + 1;
         else
             v_max_pipe_cnt := 0;
         end if;
 
         v_pipe_cnt := 0;
 
         LOOP
             $IF $$debug_flg $THEN
             dbms_output.new_line;
             $END
 
             FETCH c_brazilicms BULK COLLECT INTO t_tmp_rows LIMIT 100;
             EXIT WHEN t_tmp_rows.COUNT = 0;
 
             $IF $$debug_flg $THEN
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_tmp_rows.COUNT: ' || t_tmp_rows.COUNT);
             $END
 
             FOR v_idx IN 1..t_tmp_rows.COUNT LOOP
                 $IF $$debug_flg $THEN
                 v_str := t_tmp_rows(v_idx).hash_str;
                 $END
 
                 t_brazilicms := t_tmp_rows(v_idx).brazilicms_data;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_brazilicms.COUNT: ' || t_brazilicms.COUNT);
 
                 IF (t_brazilicms.COUNT = 2) then
                     FOR v_dbg_idx in 1..t_brazilicms.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- GUID: ' || t_brazilicms(v_dbg_idx).guid || chr(10));
                     END LOOP;
                 END IF;
                 $END
 
                 -- No point in going through the process of determining a "winner"
                 -- since there is only a single item
                 IF (t_brazilicms.COUNT = 1) THEN
                     PIPE ROW
                     (
                         typ_brazilicms_keep_item
                         (
                             row_id                  => t_brazilicms(1).guid,
                             hash_str                => t_tmp_rows(v_idx).hash_str,
                             keep_ind                => 'Y',
                             winning_column_name     => 'DEPRECATED',
                             winning_master_tax_rate => NULL
                         )
                     );
                 ELSE
                     WITH tbl AS
                     (
                         select
                             guid
                         from
                             table(t_brazilicms) tbl                
                     )
                     SELECT
                         guid AS row_id
                     BULK COLLECT INTO t_source_row_id
                     FROM tbl;
                         /*brazilicms*/ /*brazilicms_20211210*/
 
                     IF (v_idx > 1) THEN
                         t_winner_row_id.DELETE;
                         t_winner_column.DELETE;
                         t_winner_rate.DELETE;
                     END IF;
 
                     get_winner
                     (
                         ipt_brazilicms  => t_brazilicms,
                         opt_row_id      => t_winner_row_id,
                         opt_column_name => t_winner_column,
                         opt_winner_rate => t_winner_rate
                     );
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_source_row_id.COUNT: ' || t_source_row_id.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_row_id.COUNT: ' || t_winner_row_id.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_column.COUNT: ' || t_winner_column.COUNT);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ':   t_winner_rate.COUNT: ' || t_winner_rate.COUNT);
                     $END
 
 -- The logic for setting the T_RESULT_ROW_ID array is NOT NEEDED b/c the
 -- get_winner() proc will only ever return a SINGLE row (if one was found).
 --
 -- Every other row, therefore is a "loser".
 
                     IF (t_winner_row_id.COUNT = 0) THEN
                         t_winner_row_id := typ_vc2_list(t_source_row_id(1));  -- arbitrarily select a ROWID value
                         t_loser_row_id  := t_source_row_id MULTISET EXCEPT t_winner_row_id;
                     ELSE  -- There is a winner
                         t_loser_row_id  := t_source_row_id MULTISET EXCEPT t_winner_row_id;
                     END IF;
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_row_id.COUNT: ' || t_winner_row_id.COUNT);
 
                     FOR v_dbg_idx in 1..t_winner_row_id.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_winner_row_id(v_dbg_idx));
                     END LOOP;
 
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ' --');
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_winner_column.COUNT: ' || t_winner_column.COUNT);
 
                     FOR v_dbg_idx in 1..t_winner_column.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_winner_column(v_dbg_idx));
                     END LOOP;
 
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ' --');
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': t_loser_row_id.COUNT: ' || t_loser_row_id.COUNT);
 
                     FOR v_dbg_idx in 1..t_loser_row_id.COUNT LOOP
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': -- ' || t_loser_row_id(v_dbg_idx));
                     END LOOP;
                     $END
 
                     FOR v_win_idx in 1..t_winner_row_id.COUNT LOOP
                         BEGIN
                             PIPE ROW
                             (
                               --typ_brazilicms_keep_item(t_winner_row_id(v_win_idx), 'Y', t_winner_column(v_win_idx))
                                 typ_brazilicms_keep_item
                                 (
                                     row_id                  => t_winner_row_id(v_win_idx),
                                     hash_str                => t_tmp_rows(v_idx).hash_str,
                                     keep_ind                => CASE WHEN v_win_idx = 1 THEN 'Y' ELSE 'N' END,
                                     winning_column_name     => t_winner_column(v_win_idx),
                                     winning_master_tax_rate => t_winner_rate(v_win_idx)
                                 )
                             );
                         EXCEPTION
                         WHEN OTHERS THEN
                             -- In this case, there was no true winner row; therefore, an entry from the T_SOURCE_ROW_ID was
                             -- chosen, which means that none of the 13 columns was found to have a winning value.
                             IF ((sqlcode = -6533) AND (t_winner_column.COUNT = 0)) THEN
                                 PIPE ROW
                                 (
                                   --typ_brazilicms_keep_item(t_winner_row_id(v_win_idx), 'Y', 'NONE')
                                     typ_brazilicms_keep_item
                                     (
                                         row_id                  => t_winner_row_id(v_win_idx),
                                         hash_str                => t_tmp_rows(v_idx).hash_str,
                                         keep_ind                => 'Y',
                                         winning_column_name     => 'NONE',
                                         winning_master_tax_rate => NULL
                                     )
                                 );
                             END IF;
                         END;
 
                         v_pipe_cnt := v_pipe_cnt + 1;
                     END LOOP;
 
                     FOR v_lose_idx in 1..t_loser_row_id.COUNT LOOP
                         PIPE ROW
                         (
                           --typ_brazilicms_keep_item(t_loser_row_id(v_lose_idx), 'N', NULL)
                             typ_brazilicms_keep_item
                             (
                                 row_id                  => t_loser_row_id(v_lose_idx),
                                 hash_str                => t_tmp_rows(v_idx).hash_str,
                                 keep_ind                => 'N',
                                 winning_column_name     => NULL,
                                 winning_master_tax_rate => NULL
                             )
                         );
 
                         v_pipe_cnt := v_pipe_cnt + 1;
                     END LOOP;
                 END IF;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => v_str || ': v_pipe_cnt: ' || v_pipe_cnt || chr(10));
                 $END
 
                 -- need to have this check in TWO places (see below) to make sure
                 -- not to exceed the total number of rows to be piped
                 IF ((v_max_pipe_cnt > 0) AND (v_pipe_cnt >= v_max_pipe_cnt)) THEN
                     raise NO_DATA_NEEDED;
                 END IF;
             END LOOP;
 
             IF ((v_max_pipe_cnt > 0) AND (v_pipe_cnt >= v_max_pipe_cnt)) THEN
                 raise NO_DATA_NEEDED;
             END IF;
         END LOOP;
 
         CLOSE c_brazilicms;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RETURN;
     EXCEPTION
     WHEN NO_DATA_NEEDED THEN
         NULL;
 
     WHEN OTHERS THEN
         IF (c_brazilicms%ISOPEN) THEN
             CLOSE c_brazilicms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         raise_application_error
         (
             -20000, 
                 'Error:' || chr(10) || chr(10) || sqlerrm || chr(10) || chr(10) ||
             'Backtrace:' || chr(10) || dbms_utility.format_error_backtrace
         );
     END fpip_consolidate;
 
     /*
     ** The input params IP_START_ID and IP_END_ID are reserved for future use.
     */
     FUNCTION fpip_gen_brazilicms_data
     (
         ip_start_id   IN PLS_INTEGER DEFAULT 1,
         ip_end_id     IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     RETURN typ_brazilicms_list PIPELINED
     IS
         rc_icms SYS_REFCURSOR;
 
         type typ_icms_arr is table of vw_brazilicms_data%ROWTYPE;
 
         t_icms       typ_icms_arr;
         t_brazilicms typ_brazilicms_nt := typ_brazilicms_nt();
 
         r_brazilicms      typ_brazilicms_rec;
 
         v_obj          PLS_INTEGER;
 
         v_fetch_cnt PLS_INTEGER := 0;
         v_pipe_cnt  PLS_INTEGER := 0;
 
         $IF $$debug_flg $THEN
         v_dbg_fetch_cnt PLS_INTEGER := 0;
         v_max_fetch_cnt PLS_INTEGER := 1;
         $END
 
         v_rtn_name VARCHAR2(30) := 'FPIP_GEN_BRAZILICMS_DATA';
 
         $IF $$debug_flg $THEN
         E_SKIP EXCEPTION;
         $END
     BEGIN
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'START', ip_type => 'INFO');
         $END
 
         v_fetch_cnt := 0;
 
         $IF $$debug_flg $THEN
         SELECT
             COUNT(*)
         INTO
             v_max_fetch_cnt
         FROM
             tmp_icms_consolidation_sample;
 
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_max_fetch_cnt: ' || v_max_fetch_cnt);        
         $END
 
         OPEN rc_icms FOR
         SELECT
             hash_str,
             next_hash_str,
             row_cnt,
             icms_cst,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
             mun_orig,
             mat_origem,
             mat_ncm,
             mat_ex_tipi,
             guid,  
             ipi_aliq,
             icms_fcp,
             icms_aliq,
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
             cod_natop,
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
             icms_aliq_deson,
             icms_ant_enc_tr,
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
             icms_gene
         FROM
             vw_brazilicms_data;
 
         LOOP
             FETCH rc_icms BULK COLLECT INTO t_icms LIMIT 500;
             EXIT WHEN t_icms.COUNT = 0;
 
             $IF $$debug_flg $THEN
             v_dbg_fetch_cnt := v_dbg_fetch_cnt + 1;
 
             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_dbg_fetch_cnt || '] t_icms.COUNT: ' || t_icms.COUNT);
             $END
 
             -- Since there could be rows tied to the latest FETCHed HASH_STR value (rows spanning FETCHes),
             -- get any remaining rows (requires fetching 1 or more additional rows above T_ICMS.COUNT).
             <<get_remaining_rows>>
             DECLARE
                 v_rtn_name VARCHAR2(30) := 'GET_REMAINING_ROWS';
             BEGIN
                 IF (t_icms(t_icms.COUNT).hash_str = t_icms(t_icms.COUNT).next_hash_str) THEN
                     LOOP
                         t_icms.EXTEND;
 
                         FETCH rc_icms INTO t_icms(t_icms.COUNT);
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_icms.COUNT: ' || t_icms.COUNT);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'hash_str: ' || t_icms(t_icms.COUNT).hash_str);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'next_hash_str: ' || t_icms(t_icms.COUNT).next_hash_str);
                         $END
 
                         IF (t_icms(t_icms.COUNT).hash_str <> t_icms(t_icms.COUNT).next_hash_str) THEN
                             $IF $$debug_flg $THEN
                             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- Next record [' || to_char(t_icms.COUNT + 1) || '] has a different hash string');
                             $END
 
                             EXIT;
                         END IF;
                     END LOOP;
                 END IF;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '--' || chr(10) || 't_icms.COUNT: ' || t_icms.COUNT);
                 $END
             END get_remaining_rows;
 
            v_fetch_cnt := v_fetch_cnt + t_icms.COUNT;
 
            v_pipe_cnt := 0;
 
            -- Pipe out the rows from T_ICMS collection
            <<pipe_rows>>  -- This CANNOT be in a local proc due to the use of PIPE ROW (PLS-00629: PIPE statement cannot be used in non-pipelined functions)
            DECLARE
                 v_hash_str  VARCHAR2(100);
 
                 v_idx       PLS_INTEGER;
                 v_start_idx PLS_INTEGER;
                 v_end_idx   PLS_INTEGER;
 
                 v_rtn_name VARCHAR2(30) := 'PIPE_ROWS';
             BEGIN
                 v_idx := 1;
 
                 $IF $$debug_flg $THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 't_brazilicms.COUNT: ' || t_brazilicms.COUNT);
                 $END
 
                 WHILE v_idx <= t_icms.COUNT LOOP
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] hash_str: ' || t_icms(v_idx).hash_str);
                     $END
 
                     v_start_idx := v_idx;
                     v_end_idx   := ((v_idx + t_icms(v_idx).row_cnt) - 1);
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] v_start_idx: ' || v_start_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] v_end_idx: '   || v_end_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx || '] hash_str: '    || t_icms(v_start_idx).hash_str);
                     $END
 
                     t_brazilicms.DELETE;
 
                     FOR v_idx2 in v_start_idx..v_end_idx LOOP
                         $IF $$debug_flg $THEN
                         DECLARE
                             v_json varchar2(4000);
                         BEGIN
                             SELECT
                                 json_serialize
                                 (
                                     json_object
                                     (
                                         KEY 'icms_st_mva'          VALUE t_icms(v_idx2).icms_st_mva,
                                         KEY 'icms_st_mva_pos'      VALUE t_icms(v_idx2).icms_st_mva_pos,
                                         KEY 'icms_st_mva_neg'      VALUE t_icms(v_idx2).icms_st_mva_neg,
                                         KEY 'icms_st_mva_neut'     VALUE t_icms(v_idx2).icms_st_mva_neut,
                                         KEY 'icms_st_mva_aj'       VALUE t_icms(v_idx2).icms_st_mva_aj,
                                         KEY 'icms_st_perc_fx'      VALUE t_icms(v_idx2).icms_st_perc_fx,
                                         KEY 'icms_st_aliq'         VALUE t_icms(v_idx2).icms_st_aliq,
                                         KEY 'icms_st_p_red_bc'     VALUE t_icms(v_idx2).icms_st_p_red_bc,
                                         KEY 'icms_ufdest_aliq_id'  VALUE t_icms(v_idx2).icms_ufdest_aliq_id,
                                         KEY 'icms_ufdest_p_red_bc' VALUE t_icms(v_idx2).icms_ufdest_p_red_bc,
                                         KEY 'icms_ant_mva'         VALUE t_icms(v_idx2).icms_ant_mva,
                                         KEY 'icms_ant_mva_aj'      VALUE t_icms(v_idx2).icms_ant_mva_aj,
                                         KEY 'icms_ant_perc_fx'     VALUE t_icms(v_idx2).icms_ant_perc_fx,
                                         KEY 'icms_ant_aliq'        VALUE t_icms(v_idx2).icms_ant_aliq,
                                         KEY 'icms_ant_p_redbc'     VALUE t_icms(v_idx2).icms_ant_p_redbc,
                                         KEY 'icms_aliq'            VALUE t_icms(v_idx2).icms_aliq,
                                         KEY 'icms_p_red_bc'        VALUE t_icms(v_idx2).icms_p_red_bc
                                     )
                                     pretty
                                 )
                             INTO
                                 v_json
                             FROM dual;
 
                             put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_idx2 || '] json: ' || v_json);
                         END;
 
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] next_hash_str: ' || t_icms(v_idx2).next_hash_str);
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] t_brazilicms.COUNT [BEFORE]: ' || t_brazilicms.COUNT);
                         $END
 
                         r_brazilicms :=
                             typ_brazilicms_rec
                             (
                                 guid                    => t_icms(v_idx2).guid,
                                 hash_str                => t_icms(v_idx2).hash_str,
                                 mun_orig                => t_icms(v_idx2).mun_orig,
                                 ipi_aliq                => t_icms(v_idx2).ipi_aliq,
                                 icms_aliq               => t_icms(v_idx2).icms_aliq,
                                 icms_fcp                => t_icms(v_idx2).icms_fcp,
                                 icms_st_aliq            => t_icms(v_idx2).icms_st_aliq,
                                 icms_st_fcp             => t_icms(v_idx2).icms_st_fcp,
                                 icms_p_dif              => t_icms(v_idx2).icms_p_dif,
                                 icms_ant_aliq           => t_icms(v_idx2).icms_ant_aliq,
                                 icms_ant_fcp            => t_icms(v_idx2).icms_ant_fcp,
                                 icms_st_mva             => t_icms(v_idx2).icms_st_mva,
                                 icms_st_mva_aj          => t_icms(v_idx2).icms_st_mva_aj,
                                 icms_ant_mva            => t_icms(v_idx2).icms_ant_mva,
                                 icms_ant_mva_aj         => t_icms(v_idx2).icms_ant_mva_aj,
                                 icms_ufdest_fcp         => t_icms(v_idx2).icms_ufdest_fcp,
                                 icms_ufdest_aliq_id     => t_icms(v_idx2).icms_ufdest_aliq_id,
                                 icms_ufdest_cst         => t_icms(v_idx2).icms_ufdest_cst,
                                 icms_p_red_bc           => t_icms(v_idx2).icms_p_red_bc,
                                 icms_st_p_red_bc        => t_icms(v_idx2).icms_st_p_red_bc,
                                 icms_ant_p_redbc        => t_icms(v_idx2).icms_ant_p_redbc,
                                 icms_ufdest_p_red_bc    => t_icms(v_idx2).icms_ufdest_p_red_bc,
                                 cod_natop               => t_icms(v_idx2).cod_natop,
                                 cest_desc               => t_icms(v_idx2).cest_desc,
                                 icms_vig_de             => t_icms(v_idx2).icms_vig_de,
                                 icms_vig_ate            => t_icms(v_idx2).icms_vig_ate,
                                 icms_st_vig_de          => t_icms(v_idx2).icms_st_vig_de,
                                 icms_st_vig_ate         => t_icms(v_idx2).icms_st_vig_ate,
                                 icms_ufdest_vig_de      => t_icms(v_idx2).icms_ufdest_vig_de,
                                 icms_ufdest_vig_ate     => t_icms(v_idx2).icms_ufdest_vig_ate,
                                 icms_ant_vig_de         => t_icms(v_idx2).icms_ant_vig_de,
                                 icms_ant_vig_ate        => t_icms(v_idx2).icms_ant_vig_ate,
                                 ent_sai                 => t_icms(v_idx2).ent_sai,
                                 icms_aliq_deson         => t_icms(v_idx2).icms_aliq_deson,
                                 icms_ant_enc_tr         => t_icms(v_idx2).icms_ant_enc_tr,
                                 icms_bc_comp_fcp        => t_icms(v_idx2).icms_bc_comp_fcp,
                                 icms_ant_bc_comp_fcp    => t_icms(v_idx2).icms_ant_bc_comp_fcp,
                                 icms_st_bc_comp_fcp     => t_icms(v_idx2).icms_st_bc_comp_fcp,
                                 icms_ufdest_bc_comp_fcp => t_icms(v_idx2).icms_ufdest_bc_comp_fcp,
                                 icms_mot_deson          => t_icms(v_idx2).icms_mot_deson,
                                 icms_st_mva_pos         => t_icms(v_idx2).icms_st_mva_pos,
                                 icms_st_mva_neg         => t_icms(v_idx2).icms_st_mva_neg,
                                 icms_st_mva_neut        => t_icms(v_idx2).icms_st_mva_neut,
                                 packagetotal            => t_icms(v_idx2).packagetotal,
                                 icms_st_perc_fx         => t_icms(v_idx2).icms_st_perc_fx,
                                 icms_ant_perc_fx        => t_icms(v_idx2).icms_ant_perc_fx,
                                 cnae                    => t_icms(v_idx2).cnae,
                                 fullncm                 => t_icms(v_idx2).fullncm,
                                 commcodecategoryid      => t_icms(v_idx2).commcodecategoryid,
                                 cceffdate               => t_icms(v_idx2).cceffdate,
                                 icms_gene               => t_icms(v_idx2).icms_gene                                
                             );
 
 /*
                                 nvl(t_icms(v_idx2).ipi_aliq,                -1),
                                 nvl(t_icms(v_idx2).icms_aliq,               -1),
                                 nvl(t_icms(v_idx2).icms_fcp,                -1),
                                 nvl(t_icms(v_idx2).icms_st_aliq,            -1),
                                 nvl(t_icms(v_idx2).icms_st_fcp,             -1),
                                 nvl(t_icms(v_idx2).icms_p_dif,              -1),
                                 nvl(t_icms(v_idx2).icms_ant_aliq,           -1),
                                 nvl(t_icms(v_idx2).icms_ant_fcp,            -1),
                                 nvl(t_icms(v_idx2).icms_st_mva,             -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_aj,          -1),
                                 nvl(t_icms(v_idx2).icms_ant_mva,            -1),
                                 nvl(t_icms(v_idx2).icms_ant_mva_aj,         -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_fcp,         -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_aliq_id,     -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_cst,         -1),
                                 nvl(t_icms(v_idx2).icms_p_red_bc,           -1),
                                 nvl(t_icms(v_idx2).icms_st_p_red_bc,        -1),
                                 nvl(t_icms(v_idx2).icms_ant_p_redbc,       '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_p_red_bc,    -1),
                                 nvl(t_icms(v_idx2).cod_natop,              '-1'),
                                 nvl(t_icms(v_idx2).cest_desc,              '-1'),
                                 nvl(t_icms(v_idx2).icms_vig_de,            '-1'),
                                 nvl(t_icms(v_idx2).icms_vig_ate,           '-1'),
                                 nvl(t_icms(v_idx2).icms_st_vig_de,         '-1'),
                                 nvl(t_icms(v_idx2).icms_st_vig_ate,        '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_vig_de,     '-1'),
                                 nvl(t_icms(v_idx2).icms_ufdest_vig_ate,    '-1'),
                                 nvl(t_icms(v_idx2).icms_ant_vig_de,        '-1'),
                                 nvl(t_icms(v_idx2).icms_ant_vig_ate,       '-1'),
                                 nvl(t_icms(v_idx2).ent_sai,                '-1'),
                                 nvl(t_icms(v_idx2).icms_aliq_deson,         -1),
                                 nvl(t_icms(v_idx2).icms_ant_enc_tr,         -1),
                                 nvl(t_icms(v_idx2).icms_bc_comp_fcp,        -1),
                                 nvl(t_icms(v_idx2).icms_ant_bc_comp_fcp,    -1),
                                 nvl(t_icms(v_idx2).icms_st_bc_comp_fcp,     -1),
                                 nvl(t_icms(v_idx2).icms_ufdest_bc_comp_fcp, -1),
                                 nvl(t_icms(v_idx2).icms_mot_deson,          -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_pos,         -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_neg,         -1),
                                 nvl(t_icms(v_idx2).icms_st_mva_neut,        -1),
                                 nvl(t_icms(v_idx2).packagetotal,            -1),
                                 nvl(t_icms(v_idx2).icms_st_perc_fx,         -1),
                                 nvl(t_icms(v_idx2).icms_ant_perc_fx,        -1),
                                 nvl(t_icms(v_idx2).cnae,                   '-1'),
                                 nvl(t_icms(v_idx2).fullncm,                '-1'),
                                 nvl(t_icms(v_idx2).commcodecategoryid,      -1),
                                 nvl(t_icms(v_idx2).cceffdate,               -1),
                                 nvl(t_icms(v_idx2).icms_gene,              '-1')
 */
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] r_brazilicms.guid: ' || r_brazilicms.guid);
                         $END
 
                         t_brazilicms.EXTEND;
                         t_brazilicms(t_brazilicms.LAST) := r_brazilicms;
 
                         $IF $$debug_flg $THEN
                         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- [' || to_char((v_idx2 - v_start_idx) + 1) || '] t_brazilicms.COUNT [AFTER]: ' || t_brazilicms.COUNT);
                         $END
 
                         v_idx := v_idx + 1;
                     END LOOP;  -- FOR v_idx2
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '[' || v_start_idx || '] piping row...');
                     $END
 
                     PIPE ROW
                     (
                         typ_brazilicms_item
                         (
                             hash_str        => t_icms(v_start_idx).hash_str,
                             uf_origem       => t_icms(v_start_idx).uf_origem,
                             uf_destino      => t_icms(v_start_idx).uf_destino,
                             origem          => t_icms(v_start_idx).origem,
                             mat_origem      => t_icms(v_start_idx).mat_origem,
                             destinacao      => t_icms(v_start_idx).destinacao,
                             mat_ncm         => t_icms(v_start_idx).mat_ncm,
                             mat_ex_tipi     => t_icms(v_start_idx).mat_ex_tipi,
                             cest            => t_icms(v_start_idx).cest,
                             icms_cst        => t_icms(v_start_idx).icms_cst,
                             mun_dest        => t_icms(v_start_idx).mun_dest,
                             brazilicms_data => t_brazilicms
                           --t_icms(v_start_idx).mun_orig
                         )
                     );
 
                     v_pipe_cnt := v_pipe_cnt + 1;
 
                     $IF $$debug_flg $THEN
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_idx: ' || v_idx);
                     put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_pipe_cnt: ' || v_pipe_cnt);
                     $END
                 END LOOP;  --WHILE
 
                 t_brazilicms.DELETE;            
             END pipe_rows;
 
             $IF $$debug_flg $THEN
             IF (v_dbg_fetch_cnt >= v_max_fetch_cnt) THEN
                 put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'Max fetch count of [' || v_max_fetch_cnt || '] has been reached');
                 RAISE E_SKIP;
             END IF;
             $END
         END LOOP;
 
         $IF $$debug_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'v_pipe_cnt: ' || v_pipe_cnt);
         $END
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RETURN;
     EXCEPTION
     $IF $$debug_flg $THEN
     WHEN E_SKIP THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'E_SKIP exception');        
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => '-- v_pipe_cnt: ' || v_pipe_cnt);
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
     $END
     WHEN OTHERS THEN
         $IF $$debug_flg $THEN
         put_line (ip_type => 'ERROR', ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => sqlerrm);
         put_line (ip_type => 'ERROR', ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         $END
 
         IF (rc_icms%ISOPEN) THEN
             CLOSE rc_icms;
         END IF;
 
         $IF $$timing_flg $THEN
         put_line (ip_scope => v_rtn_name, ip_line_num => $$PLSQL_LINE, ip_str => 'END', ip_type => 'INFO');
         $END
 
         RAISE;
     END fpip_gen_brazilicms_data;
 
     --------------------------
     -- CVS 2022-01-05 13:15 --
     ----------------------------------------------------------------------------
     -- IP_START_ID and IP_END_ID are NOT being used.  Reserved for use with
     -- DBMS_PARALLEL_EXECUTE.  (TODO)
     ----------------------------------------------------------------------------
     PROCEDURE load_tmp_icms_consolidation_01
     (
         ip_start_id IN PLS_INTEGER DEFAULT 1,
         ip_end_id   IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     IS
         v_row_cnt integer := 0;
         v_prefix_str varchar2(100) := 'load_tmp_icms_consolidation_01[' || ip_start_id || ', ' || ip_end_id || ']: ';        
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_01) Has STARTED (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_01',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_02',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEXes');
 
         EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_01';
         EXECUTE IMMEDIATE 'TRUNCATE TABLE err$tmp_icms_consolidation_01';
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE tables');
 
         INSERT /*+ APPEND */ INTO tmp_icms_consolidation_01
         (
             --row_num,
             hash_str,
             icms_cst,
             priority_rank,
             icms_cst_priority_value,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
           --mun_orig,       -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
             mat_origem,
             mat_ncm,
             mat_ex_tipi
         )
         WITH tbl1 AS
         (
             SELECT DISTINCT
                 nvl(ticms.icms_cst, '-1')  AS icms_cst,
                 pri.priority_value         AS icms_cst_priority_value,
                 ticms.uf_origem,
                 ticms.uf_destino,
                 nvl(ticms.mun_dest, '-1')  AS mun_dest,
               --nvl(ticms.mun_orig, '-1')  AS mun_orig,
                 ticms.mat_ncm,
                 nvl(ticms.mat_ex_tipi, -1) AS mat_ex_tipi,
                 nvl(ticms.cest, '-1')      AS cest,
                 ticms.origem,
                 ticms.destinacao,
                 ticms.mat_origem
             FROM
                 brazilsystaxicmscest_stage ticms
                 LEFT JOIN icms_priority pri ON (nvl(ticms.icms_cst, '-1') = pri.icms_code)
             WHERE
                     1 = 1
                 AND pri.priority_category = 'ICMS_CST'
         )
         --select * from tbl1;
         ,tbl2 AS  /* CST Code prioritization */
         (
             SELECT
                 tbl1.*,
                 DENSE_RANK()  --ROW_NUMBER()
                     OVER 
                     (
                         PARTITION BY
                             tbl1.uf_origem,
                             tbl1.uf_destino,
                             tbl1.mun_dest,
                           --tbl1.mun_orig,
                             tbl1.mat_ncm,
                             tbl1.mat_ex_tipi,
                             tbl1.cest,
                             tbl1.origem,
                             tbl1.destinacao,
                             tbl1.mat_origem
                         ORDER BY icms_cst_priority_value
                     ) AS priority_rank
             FROM tbl1
         )
         --select * from tbl2;
         SELECT DISTINCT
             --The transaction will be based on the following criteria:
             --    Jurisdiction Information: UF_ORIGEM, UF_DESTINO, MUN_ORIG, MUN_DEST
             --
             --    Category Information: MAT_NCM, MAT_EX_TIPI, CEST
             --
             --    Qualifier Category: ORIGEM (SellerCondQC), DESTINACAO (BuyerCondQC), MAT_ORIGEM (MaterialOriginQC)
             standard_hash  -- This will be used in the BRAZILICMS table to
             (              -- allow for joining to the TMP_ICMS_CONSOLIDATION_01 table.
                 nvl(icms_cst, '***NULL***')    ||
                 nvl(uf_origem, '***NULL***')   ||
                 nvl(uf_destino, '***NULL***')  ||
                 nvl(cest, '***NULL***')        ||
                 nvl(destinacao, '***NULL***')  ||
                 nvl(origem, '***NULL***')      ||
                 nvl(mun_dest, '***NULL***')    ||
               --nvl(mun_orig, '***NULL***')    ||
                 nvl(to_char(mat_origem), '-1') ||
                 nvl(to_char(mat_ncm), '-1')    ||
                 nvl(to_char(mat_ex_tipi), '-1')
             ) AS hash_str,
             icms_cst,
             priority_rank,
             icms_cst_priority_value,
             uf_origem,
             uf_destino,
             cest,
             destinacao,
             origem,
             mun_dest,
           --mun_orig,
             mat_origem,
             mat_ncm,
             mat_ex_tipi
         FROM tbl2
       --WHERE
       --    priority_rank = 1
         LOG ERRORS INTO err$tmp_icms_consolidation_01 REJECT LIMIT UNLIMITED;
 
         v_row_cnt := SQL%ROWCOUNT;        
         COMMIT;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- [' || v_row_cnt || '] rows INSERTed');
 
         SELECT
             COUNT(*)
         INTO
             v_row_cnt
         FROM
             err$tmp_icms_consolidation_01;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_01');
 
         pkg_db_util.create_object
         (
             ip_object_type => 'INDEX',
             ip_object_name => 'IDX_TMP_ICMS_CONSOLIDATION_01',
             ip_sql         => q'[CREATE INDEX idx_tmp_icms_consolidation_01
 ON tmp_icms_consolidation_01
 (
     NVL(icms_cst, '-1'),
     mat_ncm,
     uf_origem,
     uf_destino,
     origem,
     destinacao,
     NVL(cest, '-1'),
     NVL(mun_dest, '-1'),
     NVL(mat_ex_tipi, -1),
     mat_origem
 )
 NOLOGGING
 TABLESPACE DMCDI_INDEX
 PCTFREE 5
 INITRANS 2
 MAXTRANS 255
 STORAGE
 (
     INITIAL     235995136
     NEXT        20480000
     PCTINCREASE 0
     MINEXTENTS  1
     MAXEXTENTS  1000
 )]'
         );        
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_tmp_icms_consolidation_01');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_01',
             ip_index_name      => 'IDX_TMP_ICMS_CONSOLIDATION_02',
             ip_column_list     => 'PRIORITY_RANK',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_logging_mode    => 'NOLOGGING',
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_tmp_icms_consolidation_02');
 
 ----------------------------------------------------------------
 -- Not needed unless IP_START_ID and IP_END_ID params are used.
 ----------------------------------------------------------------
 --        EXECUTE IMMEDIATE 'CREATE UNIQUE INDEX uidx_tmp_icms_consolidation_01
 --ON tmp_icms_consolidation_01(row_num)
 --TABLESPACE DMCDI_INDEX';
 --
 --        fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX uidx_tmp_icms_consolidation_01');
 --        COMMIT;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_01) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_tmp_icms_consolidation_01;
 
     PROCEDURE load_stats_table IS
         v_prefix_str varchar2(100) := 'load_stats_table: ';
         v_sql        varchar2(10000);
     Begin
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_stats_table) iS Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_01',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_02',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => 'IDX_ICMS_CONSOL_STATS_03',
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEXes');
 
         EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_stats';
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE');
 
         v_sql := q'[INSERT /*+ APPEND PARALLEL(6) NOLOGGING */ INTO tmp_icms_consolidation_stats
 (
     hash_str,
     icms_cst,
     uf_origem,
     uf_destino,
     cest,
     destinacao,
     origem,
     mun_dest,
   --mun_orig,      -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
     mat_origem,
     mat_ncm,
     mat_ex_tipi,
     row_cnt,
     c_icms_st_mva,
     c_icms_st_aliq,
     c_icms_ant_mva,
     c_icms_ant_aliq,
     icms_st_perc_fx_uniq_cnt,
     icms_st_mva_pos_uniq_cnt,
     icms_st_mva_neg_uniq_cnt,
     icms_st_mva_neut_uniq_cnt,
     icms_st_mva_aj_uniq_cnt,
     icms_st_mva_uniq_cnt,
     icms_st_aliq_uniq_cnt,
     icms_st_p_red_bc_uniq_cnt,
     icms_ufdest_aliq_id_uniq_cnt,
     icms_ufdest_p_red_bc_uniq_cnt,
     icms_ant_perc_fx_uniq_cnt,
     icms_ant_mva_aj_uniq_cnt,
     icms_ant_mva_uniq_cnt,
     icms_ant_aliq_uniq_cnt,
     icms_ant_p_redbc_uniq_cnt,
     icms_aliq_uniq_cnt,
     icms_p_red_bc_uniq_cnt
     --total_uniq_cnt
 )
 SELECT
     tmp.hash_str,
     tmp.icms_cst,
     tmp.uf_origem,
     tmp.uf_destino,
     tmp.cest,
     tmp.destinacao,
     tmp.origem,
     tmp.mun_dest,
   --tmp.mun_orig,  -- Added per updated https://vertexinc.atlassian.net/wiki/spaces/DMO/pages/3495919645/ICMS+Rule+Consolidation
     tmp.mat_origem,
     tmp.mat_ncm,
     tmp.mat_ex_tipi,
     COUNT(*) AS row_cnt,
   /*
   ** These COUNTs have been remnoved due to performance impact.
   */
   --COUNT(DISTINCT COALESCE(icms_st_mva_pos,  icms_st_mva_neg, icms_st_mva_neut, icms_st_mva_aj, icms_st_mva, -1)) AS c_icms_st_mva,    -- in spreadsheet, Column G (C_ICMS_ST_MVA)
   --COUNT(DISTINCT COALESCE(icms_st_perc_fx,  icms_st_aliq,  -1))                                                  AS c_icms_st_aliq,   -- in spreadsheet, Column H (C_ICMS_ST_ALIQ)
   --COUNT(DISTINCT COALESCE(icms_ant_mva_aj,  icms_ant_mva,  -1))                                                  AS c_icms_ant_mva,   -- in spreadsheet, Column L (C_ICMS_ANT_MVA)
   --COUNT(DISTINCT COALESCE(icms_ant_perc_fx, icms_ant_aliq, -1))                                                  AS c_icms_ant_aliq,  -- in spreadsheet, Column M (C_ICMS_ANT_ALIQ)
     -1 AS c_icms_st_mva,
     -1 AS c_icms_st_aliq,
     -1 AS c_icms_ant_mva,
     -1 AS c_icms_ant_aliq,
     COUNT(DISTINCT NVL(icms_st_perc_fx,      -1))     AS icms_st_perc_fx_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_pos,      -1))     AS icms_st_mva_pos_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_neg,      -1))     AS icms_st_mva_neg_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_neut,     -1))     AS icms_st_mva_neut_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva_aj,       -1))     AS icms_st_mva_aj_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_mva,          -1))     AS icms_st_mva_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_aliq,         -1))     AS icms_st_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_st_p_red_bc,     -1))     AS icms_st_p_red_bc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ufdest_aliq_id,  -1))     AS icms_ufdest_aliq_id_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ufdest_p_red_bc, -1))     AS icms_ufdest_p_red_bc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_perc_fx,     -1))     AS icms_ant_perc_fx_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_mva_aj,      -1))     AS icms_ant_mva_aj_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_mva,         -1))     AS icms_ant_mva_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_aliq,        -1))     AS icms_ant_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_ant_p_redbc,     -1))     AS icms_ant_p_redbc_uniq_cnt,
     COUNT(DISTINCT NVL(icms_aliq,            -1))     AS icms_aliq_uniq_cnt,
     COUNT(DISTINCT NVL(icms_p_red_bc,        -1))     AS icms_p_red_bc_uniq_cnt
 FROM
     tmp_icms_consolidation_01 tmp,
     brazilsystaxicmscest_stage icms
 WHERE
         1=1
     AND tmp.priority_rank = 1
     AND nvl(icms.icms_cst, '-1')  = tmp.icms_cst
     AND icms.mat_ncm              = tmp.mat_ncm
     AND icms.uf_origem            = tmp.uf_origem
     AND icms.uf_destino           = tmp.uf_destino
     AND icms.origem               = tmp.origem
     AND icms.destinacao           = tmp.destinacao
     AND nvl(icms.cest, '-1')      = nvl(tmp.cest, '-1')
     AND nvl(icms.mun_dest, '-1')  = nvl(tmp.mun_dest, '-1')
   --AND nvl(icms.mun_orig, '-1')  = nvl(tmp.mun_orig, '-1')
     AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
     AND icms.mat_origem           = tmp.mat_origem
 GROUP BY
     hash_str,
     tmp.icms_cst,
     tmp.mat_ncm,
     tmp.uf_origem,
     tmp.uf_destino,
     tmp.destinacao,
     tmp.cest,
     tmp.mun_dest,
   --tmp.mun_orig,
     tmp.mat_ex_tipi,
     tmp.origem,
     tmp.mat_origem
 ]';
 
         EXECUTE IMMEDIATE v_sql;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO tmp_icms_consolidation_stats');
 
         pkg_db_util.create_object
         (
             ip_object_type => 'INDEX',
             ip_object_name => 'idx_icms_consol_stats_01',
             ip_sql         => q'[CREATE INDEX idx_icms_consol_stats_01
 ON tmp_icms_consolidation_stats
 (
     NVL(icms_cst, '-1'),
     mat_ncm,
     uf_origem,
     uf_destino,
     origem,
     destinacao,
     NVL(cest, '-1'),
     NVL(mun_dest, '-1'),
     NVL(mat_ex_tipi, -1),
     mat_origem
 )
 NOLOGGING
 TABLESPACE DMCDI_INDEX
 PCTFREE 5
 INITRANS 2
 MAXTRANS 255
 STORAGE
 (
     INITIAL     235995136
     NEXT        20480000
     PCTINCREASE 0
     MINEXTENTS  1
     MAXEXTENTS  1000
 )]'
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_01');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_STATS',
             ip_index_name      => 'IDX_ICMS_CONSOL_STATS_02',
             ip_column_list     => 'ROW_CNT',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_logging_mode    => 'NOLOGGING',
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_02');
 
         pkg_db_util.create_index
         (
             ip_table_name      => 'TMP_ICMS_CONSOLIDATION_STATS',
             ip_index_name      => 'IDX_ICMS_CONSOL_STATS_03',
             ip_column_list     => 'HASH_STR',
             ip_tablespace_name => 'DMCDI_INDEX',
             ip_unique_flg      => FALSE,
             ip_parallel        => NULL,
             ip_pctfree         => 5,
             ip_initrans        => 2,
             ip_maxtrans        => 255,
             ip_initial_extent  => 235995136,
             ip_next_extent     => 20480000,
             ip_pctincrease     => 0,
             ip_minextents      => 1,
             ip_maxextents      => 1000,
             ip_replace_flg     => FALSE,
             ip_exec_flg        => TRUE
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX idx_icms_consol_stats_03');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_stats_table) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_stats_table;
 
     PROCEDURE load_tmp_icms_consolidation_02
     (
         ip_load_fpip_consolidate_ind   IN VARCHAR2 DEFAULT 'Y',
         ip_load_uniq_cnt_all_lte_1_ind IN VARCHAR2 DEFAULT 'Y',
         ip_truncate_ind                IN VARCHAR2 DEFAULT 'Y',
         ip_start_id                    IN PLS_INTEGER DEFAULT 1,
         ip_end_id                      IN PLS_INTEGER DEFAULT C_MAX_PLS_INTEGER
     )
     IS
         v_prefix_str VARCHAR2(100) := 'load_tmp_icms_consolidation_02[' || ip_start_id || ', ' || ip_end_id || ']: ';
 
         v_load_fpip_consolidate_flg   BOOLEAN;
         v_load_uniq_cnt_all_lte_1_flg BOOLEAN;
         v_truncate_flg                BOOLEAN;
 
         PROCEDURE load_fpip_consolidate IS
             v_return  INTEGER;
             v_row_cnt INTEGER := 0;
 
             v_prefix_str VARCHAR2(100) := '-- load_fpip_consolidate: ';
         BEGIN
             /*
             ** Make sure that the cursor for this query does NOT get pinned in the shared pool.
             ** This SHOULD help with the situation where if there is a change in the ICMS_PRIORITY table,
             ** the changes will always be incorporated with the execution of this function.
             */
             v_return := f_invalidate_object (USER, 'FMAC_ICMS_MAX_RATE_SQL', 'FUNCTION');
             v_return := f_invalidate_object (USER, 'FMAC_GEN_BRAZILICMS_DATA_SQL', 'FUNCTION');
 
             INSERT /*+ APPEND*/ INTO tmp_icms_consolidation_02 (row_id, hash_str, keep_ind, winning_column_name, winning_master_tax_rate)
             SELECT distinct
                 row_id, hash_str, keep_ind, winning_column_name, winning_master_tax_rate
             FROM
                 TABLE
                 (
                     pkg_icms_consolidation.fpip_consolidate(ip_start_id, ip_end_id)
                 )
             LOG ERRORS INTO err$tmp_icms_consolidation_02 REJECT LIMIT UNLIMITED;
 
             v_row_cnt := SQL%ROWCOUNT;        
             COMMIT;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows INSERTed');
 
             SELECT
                 COUNT(*)
             INTO
                 v_row_cnt
             FROM
                 err$tmp_icms_consolidation_02;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_02');
         END load_fpip_consolidate;
 
         PROCEDURE load_uniq_cnt_all_lte_1 IS
             v_row_cnt    INTEGER := 0;
             v_prefix_str VARCHAR2(100) := '-- load_uniq_cnt_all_lte_1: ';
         BEGIN
             INSERT /*+ APPEND */ INTO tmp_icms_consolidation_02 (row_id, hash_str, keep_ind)
             WITH tbl AS
             (
                 SELECT
                     hash_str,
                     icms_cst,
                     mat_ncm,
                     uf_origem,
                     uf_destino,
                     origem,
                     destinacao,
                     cest,
                     mun_dest,
                   --mun_orig,
                     mat_ex_tipi,
                     mat_origem,
                     row_cnt,
                     icms_st_mva_pos_uniq_cnt,
                     icms_st_mva_neg_uniq_cnt,
                     icms_st_mva_neut_uniq_cnt,
                     icms_st_mva_aj_uniq_cnt,
                     icms_st_mva_uniq_cnt,
                     icms_st_aliq_uniq_cnt,
                     icms_st_p_red_bc_uniq_cnt,
                     icms_ufdest_aliq_id_uniq_cnt,
                     icms_ufdest_p_red_bc_uniq_cnt,
                     icms_ant_mva_aj_uniq_cnt,
                     icms_ant_mva_uniq_cnt,
                     icms_ant_aliq_uniq_cnt,
                     icms_ant_p_redbc_uniq_cnt        
                 FROM
                     tmp_icms_consolidation_stats tmp
                 WHERE
                     NOT EXISTS
                     (
                         SELECT NULL
                         FROM
                             tmp_icms_consolidation_02
                         WHERE
                             hash_str = tmp.hash_str
                     )
                     AND tmp.row_cnt >= 2
                     AND
                     (
                         tmp.icms_st_mva_pos_uniq_cnt      <= 1 AND
                         tmp.icms_st_mva_neg_uniq_cnt      <= 1 AND
                         tmp.icms_st_mva_neut_uniq_cnt     <= 1 AND
                         tmp.icms_st_mva_aj_uniq_cnt       <= 1 AND
                         tmp.icms_st_mva_uniq_cnt          <= 1 AND
                         tmp.icms_st_aliq_uniq_cnt         <= 1 AND
                         tmp.icms_st_p_red_bc_uniq_cnt     <= 1 AND
                         tmp.icms_ufdest_aliq_id_uniq_cnt  <= 1 AND
                         tmp.icms_ufdest_p_red_bc_uniq_cnt <= 1 AND
                         tmp.icms_ant_mva_aj_uniq_cnt      <= 1 AND
                         tmp.icms_ant_mva_uniq_cnt         <= 1 AND
                         tmp.icms_ant_aliq_uniq_cnt        <= 1 AND
                         tmp.icms_ant_p_redbc_uniq_cnt     <= 1
                     )
             )
             --select * from tbl;
             ,tbl2 as
             (
                 SELECT
                     tmp.hash_str,
                     icms.rowid as row_id,
                     icms.mun_orig,
                     icms.icms_aliq,
                     icms.icms_st_aliq,
                     icms.icms_ant_aliq,
                     icms.icms_st_mva,
                     icms.icms_st_mva_aj,
                     icms.icms_ant_mva,
                     icms.icms_ant_mva_aj,
                     icms.icms_ufdest_aliq_id,
                     icms.icms_st_p_red_bc,
                     icms.icms_ant_p_redbc,
                     icms.icms_ufdest_p_red_bc,
                     icms.icms_st_mva_pos,
                     icms.icms_st_mva_neg,
                     icms.icms_st_mva_neut,
                     icms.ipi_aliq,
                     icms.icms_fcp,
                     icms.icms_st_fcp,
                     icms.icms_p_dif,
                     icms.icms_ant_fcp,
                     icms.icms_ufdest_fcp,
                     icms.icms_ufdest_cst,
                     icms.icms_p_red_bc,
                     icms.cod_natop,
                     icms.cest_desc,
                     icms.icms_vig_de,
                     icms.icms_vig_ate,
                     icms.icms_st_vig_de,
                     icms.icms_st_vig_ate,
                     icms.icms_ufdest_vig_de,
                     icms.icms_ufdest_vig_ate,
                     icms.icms_ant_vig_de,
                     icms.icms_ant_vig_ate,
                     icms.ent_sai,
                     icms.icms_aliq_deson,
                     icms.icms_ant_enc_tr,
                     icms.icms_bc_comp_fcp,
                     icms.icms_ant_bc_comp_fcp,
                     icms.icms_st_bc_comp_fcp,
                     icms.icms_ufdest_bc_comp_fcp,
                     icms.icms_mot_deson,
                     icms.packagetotal,
                     icms.icms_st_perc_fx,
                     icms.icms_ant_perc_fx,
                     icms.cnae,
                     icms.fullncm,
                     icms.commcodecategoryid,
                     icms.cceffdate,
                     icms.icms_gene
                 FROM
                     tbl tmp,
                     brazilsystaxicmscest_stage icms
                 WHERE
             --        tmp.row_cnt >= 2 and
             --        (
             --            tmp.icms_st_mva_pos_uniq_cnt      <= 1 AND
             --            tmp.icms_st_mva_neg_uniq_cnt      <= 1 AND
             --            tmp.icms_st_mva_neut_uniq_cnt     <= 1 AND
             --            tmp.icms_st_mva_aj_uniq_cnt       <= 1 AND
             --            tmp.icms_st_mva_uniq_cnt          <= 1 AND
             --            tmp.icms_st_aliq_uniq_cnt         <= 1 AND
             --            tmp.icms_st_p_red_bc_uniq_cnt     <= 1 AND
             --            tmp.icms_ufdest_aliq_id_uniq_cnt  <= 1 AND
             --            tmp.icms_ufdest_p_red_bc_uniq_cnt <= 1 AND
             --            tmp.icms_ant_mva_aj_uniq_cnt      <= 1 AND
             --            tmp.icms_ant_mva_uniq_cnt         <= 1 AND
             --            tmp.icms_ant_aliq_uniq_cnt        <= 1 AND
             --            tmp.icms_ant_p_redbc_uniq_cnt     <= 1
             --        )
                         nvl(icms.icms_cst, '-1') = nvl(tmp.icms_cst, '-1')
                     AND icms.mat_ncm = tmp.mat_ncm
                     AND icms.uf_origem = tmp.uf_origem
                     AND icms.uf_destino = tmp.uf_destino
                     AND icms.origem = tmp.origem
                     AND icms.destinacao = tmp.destinacao
                     AND nvl(icms.cest, '-1') = nvl(tmp.cest, '-1')
                     AND nvl(icms.mun_dest, '-1') = nvl(tmp.mun_dest, '-1')
                   --AND nvl(icms.mun_orig, '-1') = nvl(tmp.mun_orig, '-1')
                     AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
                     AND icms.mat_origem = tmp.mat_origem
             )
             --select * from tbl2;
             ,tbl3 as
             (
                 SELECT
                     row_number() OVER(PARTITION BY hash_str ORDER BY hash_str) AS row_num,
                     hash_str,
                     row_id,
                     mun_orig,
                     icms_aliq,
                     icms_st_aliq,
                     icms_ant_aliq,
                     icms_st_mva,
                     icms_st_mva_aj,
                     icms_ant_mva,
                     icms_ant_mva_aj,
                     icms_ufdest_aliq_id,
                     icms_st_p_red_bc,
                     icms_ant_p_redbc,
                     icms_ufdest_p_red_bc,
                     icms_st_mva_pos,
                     icms_st_mva_neg,
                     icms_st_mva_neut,
                     ipi_aliq,
                     icms_fcp,
                     icms_st_fcp,
                     icms_p_dif,
                     icms_ant_fcp,
                     icms_ufdest_fcp,
                     icms_ufdest_cst,
                     icms_p_red_bc,
                     cod_natop,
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
                     icms_aliq_deson,
                     icms_ant_enc_tr,
                     icms_bc_comp_fcp,
                     icms_ant_bc_comp_fcp,
                     icms_st_bc_comp_fcp,
                     icms_ufdest_bc_comp_fcp,
                     icms_mot_deson,
                     packagetotal,
                     icms_st_perc_fx,
                     icms_ant_perc_fx,
                     cnae,
                     fullncm,
                     commcodecategoryid,
                     cceffdate,
                     icms_gene
                 FROM tbl2
             )
             SELECT
                 row_id, hash_str, CASE WHEN row_num = 1 THEN 'Y' ELSE 'N' END AS keep_ind
             FROM tbl3
             LOG ERRORS INTO err$tmp_icms_consolidation_02 REJECT LIMIT UNLIMITED;
 
 -- Use WHERE of you only want the "winners" (KEEP_IND = 'Y')
 --            WHERE
 --                row_num = 1;
 
             v_row_cnt := SQL%ROWCOUNT;        
             COMMIT;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows INSERTed');
 
             SELECT
                 COUNT(*)
             INTO
                 v_row_cnt
             FROM
                 err$tmp_icms_consolidation_02;
 
             fn_insert_message_02(in_messagetext => v_prefix_str || ' [' || v_row_cnt || '] rows in table ERR$TMP_ICMS_CONSOLIDATION_02');
         END load_uniq_cnt_all_lte_1;
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_02) Is Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_load_fpip_consolidate_ind: '   || ip_load_fpip_consolidate_ind);
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_load_uniq_cnt_all_lte_1_ind: ' || ip_load_uniq_cnt_all_lte_1_ind);
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ip_truncate_ind: ' || ip_truncate_ind);
 
         v_load_fpip_consolidate_flg :=
             CASE UPPER(ip_load_fpip_consolidate_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         v_load_uniq_cnt_all_lte_1_flg :=
             CASE UPPER(ip_load_uniq_cnt_all_lte_1_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         v_truncate_flg :=
             CASE UPPER(ip_truncate_ind)
                 WHEN 'Y' THEN TRUE
                 ELSE FALSE
             END;
 
         IF (v_truncate_flg) THEN
             EXECUTE IMMEDIATE 'TRUNCATE TABLE tmp_icms_consolidation_02';
             EXECUTE IMMEDIATE 'TRUNCATE TABLE err$tmp_icms_consolidation_02';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE');
         END IF;
 
         IF (v_load_fpip_consolidate_flg) THEN
             load_fpip_consolidate;
         END IF;
 
         IF (v_load_uniq_cnt_all_lte_1_flg) THEN
             load_uniq_cnt_all_lte_1;
         END IF;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (load_tmp_icms_consolidation_02) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END load_tmp_icms_consolidation_02;
 
     PROCEDURE refresh_mvs IS
         v_ins_cnt    PLS_INTEGER;
 
         v_index_name VARCHAR2(50);
         v_mv_name    VARCHAR2(30);
 
         v_prefix_str VARCHAR2(100) := 'refresh_mvs: ';
 
         PROCEDURE do_insert_01(op_ins_cnt OUT PLS_INTEGER) IS
         BEGIN
             INSERT /*+ APPEND */ INTO mv_brazilsystaxicms_final
             (
                 row_id,
                 keep_ind,
                 hash_str,
                 uf_origem,
                 uf_destino,
                 icms_aliq,
                 origem,
                 mat_origem,
                 destinacao,
                 mat_ncm,
                 mat_ex_tipi,
                 cest,
                 icms_cst,
                 mun_dest,
                 mun_orig,
                 icms_st_mva_pos,
                 icms_st_mva_neg,
                 icms_st_mva_neut,
                 icms_st_mva_aj,
                 icms_st_mva,
                 icms_st_aliq,
                 icms_st_p_red_bc,
                 icms_ufdest_aliq_id,
                 icms_ufdest_p_red_bc,
                 icms_ant_mva_aj,
                 icms_ant_mva,
                 icms_ant_aliq,
                 icms_ant_p_redbc,
                 ipi_aliq,
                 icms_fcp,
                 icms_st_fcp,
                 icms_p_dif,
                 icms_ant_fcp,
                 icms_ufdest_fcp,
                 icms_ufdest_cst,
                 icms_p_red_bc,
                 cod_natop,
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
                 icms_aliq_deson,
                 icms_ant_enc_tr,
                 icms_bc_comp_fcp,
                 icms_ant_bc_comp_fcp,
                 icms_st_bc_comp_fcp,
                 icms_ufdest_bc_comp_fcp,
                 icms_mot_deson,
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
             SELECT /*+ PARALLEL(6) */
                 tmp.row_id,
                 tmp.keep_ind,
                 tmp.hash_str,    
                 icms.uf_origem,
                 icms.uf_destino,
                 icms.icms_aliq,
                 icms.origem,
                 icms.mat_origem,
                 icms.destinacao,
                 icms.mat_ncm,
                 icms.mat_ex_tipi,
                 icms.cest,
                 icms.icms_cst,
                 icms.mun_dest,
                 icms.mun_orig,
                 icms.icms_st_mva_pos,
                 icms.icms_st_mva_neg,
                 icms.icms_st_mva_neut,
                 icms.icms_st_mva_aj,
                 icms.icms_st_mva,
                 icms.icms_st_aliq,
                 icms.icms_st_p_red_bc,
                 icms.icms_ufdest_aliq_id,
                 icms.icms_ufdest_p_red_bc,
                 icms.icms_ant_mva_aj,
                 icms.icms_ant_mva,
                 icms.icms_ant_aliq,
                 icms.icms_ant_p_redbc,
                 icms.ipi_aliq,
                 icms.icms_fcp,
                 icms.icms_st_fcp,
                 icms.icms_p_dif,
                 icms.icms_ant_fcp,
                 icms.icms_ufdest_fcp,
                 icms.icms_ufdest_cst,
                 icms.icms_p_red_bc,
                 icms.cod_natop,
                 icms.cest_desc,
                 icms.icms_vig_de,
                 icms.icms_vig_ate,
                 icms.icms_st_vig_de,
                 icms.icms_st_vig_ate,
                 icms.icms_ufdest_vig_de,
                 icms.icms_ufdest_vig_ate,
                 icms.icms_ant_vig_de,
                 icms.icms_ant_vig_ate,
                 icms.ent_sai,
                 icms.icms_aliq_deson,
                 icms.icms_ant_enc_tr,
                 icms.icms_bc_comp_fcp,
                 icms.icms_ant_bc_comp_fcp,
                 icms.icms_st_bc_comp_fcp,
                 icms.icms_ufdest_bc_comp_fcp,
                 icms.icms_mot_deson,
                 icms.packagetotal,
                 icms.icms_st_perc_fx,
                 icms.icms_ant_perc_fx,
                 icms.cnae,
                 icms.fullncm,
                 icms.commcodecategoryid,
                 icms.cceffdate,
                 icms.icms_gene,
                 icms.icms_dif_aliq_nc,
                 icms.ICMS_INF_ADIC
             FROM
                 brazilsystaxicmscest_stage icms,
                 tmp_icms_consolidation_02  tmp
             WHERE
                 --tmp.keep_ind = 'Y' AND
                 --rownum < 2 and
                 icms.rowid = tmp.row_id;
 
             op_ins_cnt := SQL%ROWCOUNT;
 
             COMMIT;
         END do_insert_01;
 
         PROCEDURE do_insert_02(op_ins_cnt OUT PLS_INTEGER) IS
         BEGIN
             INSERT /*+ PARALLEL(4) */ INTO mv_brazilsystaxicms_final
             (
                 row_id,
                 keep_ind,
                 hash_str,
                 uf_origem,
                 uf_destino,
                 icms_aliq,
                 origem,
                 mat_origem,
                 destinacao,
                 mat_ncm,
                 mat_ex_tipi,
                 cest,
                 icms_cst,
                 mun_dest,
                 mun_orig,
                 icms_st_mva_pos,
                 icms_st_mva_neg,
                 icms_st_mva_neut,
                 icms_st_mva_aj,
                 icms_st_mva,
                 icms_st_aliq,
                 icms_st_p_red_bc,
                 icms_ufdest_aliq_id,
                 icms_ufdest_p_red_bc,
                 icms_ant_mva_aj,
                 icms_ant_mva,
                 icms_ant_aliq,
                 icms_ant_p_redbc,
                 ipi_aliq,
                 icms_fcp,
                 icms_st_fcp,
                 icms_p_dif,
                 icms_ant_fcp,
                 icms_ufdest_fcp,
                 icms_ufdest_cst,
                 icms_p_red_bc,
                 cod_natop,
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
                 icms_aliq_deson,
                 icms_ant_enc_tr,
                 icms_bc_comp_fcp,
                 icms_ant_bc_comp_fcp,
                 icms_st_bc_comp_fcp,
                 icms_ufdest_bc_comp_fcp,
                 icms_mot_deson,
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
             SELECT /*+ PARALLEL(4) INDEX(tmp idx_icms_consol_stats_02) */
                 rowidtochar(icms.rowid) as row_id,
                 'Y' as keep_ind,
                 tmp.hash_str,
                 icms.uf_origem,
                 icms.uf_destino,
                 icms.icms_aliq,
                 icms.origem,
                 icms.mat_origem,
                 icms.destinacao,
                 icms.mat_ncm,
                 icms.mat_ex_tipi,
                 icms.cest,
                 icms.icms_cst,
                 icms.mun_dest,
                 icms.mun_orig,
                 icms.icms_st_mva_pos,
                 icms.icms_st_mva_neg,
                 icms.icms_st_mva_neut,
                 icms.icms_st_mva_aj,
                 icms.icms_st_mva,
                 icms.icms_st_aliq,
                 icms.icms_st_p_red_bc,
                 icms.icms_ufdest_aliq_id,
                 icms.icms_ufdest_p_red_bc,
                 icms.icms_ant_mva_aj,
                 icms.icms_ant_mva,
                 icms.icms_ant_aliq,
                 icms.icms_ant_p_redbc,
                 icms.ipi_aliq,
                 icms.icms_fcp,
                 icms.icms_st_fcp,
                 icms.icms_p_dif,
                 icms.icms_ant_fcp,
                 icms.icms_ufdest_fcp,
                 icms.icms_ufdest_cst,
                 icms.icms_p_red_bc,
                 icms.cod_natop,
                 icms.cest_desc,
                 icms.icms_vig_de,
                 icms.icms_vig_ate,
                 icms.icms_st_vig_de,
                 icms.icms_st_vig_ate,
                 icms.icms_ufdest_vig_de,
                 icms.icms_ufdest_vig_ate,
                 icms.icms_ant_vig_de,
                 icms.icms_ant_vig_ate,
                 icms.ent_sai,
                 icms.icms_aliq_deson,
                 icms.icms_ant_enc_tr,
                 icms.icms_bc_comp_fcp,
                 icms.icms_ant_bc_comp_fcp,
                 icms.icms_st_bc_comp_fcp,
                 icms.icms_ufdest_bc_comp_fcp,
                 icms.icms_mot_deson,
                 icms.packagetotal,
                 icms.icms_st_perc_fx,
                 icms.icms_ant_perc_fx,
                 icms.cnae,
                 icms.fullncm,
                 icms.commcodecategoryid,
                 icms.cceffdate,
                 icms.icms_gene,
                 icms.icms_dif_aliq_nc,
                 icms.ICMS_INF_ADIC
             FROM
                 tmp_icms_consolidation_stats tmp,
                 brazilsystaxicmscest_stage   icms
             WHERE
                     tmp.row_cnt = 1
                 AND nvl(icms.icms_cst, '-1') = nvl(tmp.icms_cst, '-1')
                 AND icms.mat_ncm = tmp.mat_ncm
                 AND icms.uf_origem = tmp.uf_origem
                 AND icms.uf_destino = tmp.uf_destino
                 AND icms.origem = tmp.origem
                 AND icms.destinacao = tmp.destinacao
                 AND nvl(icms.cest, '-1') = nvl(tmp.cest, '-1')
                 AND nvl(icms.mun_dest, '-1') = nvl(tmp.mun_dest, '-1')
                 AND nvl(icms.mat_ex_tipi, -1) = nvl(tmp.mat_ex_tipi, -1)
                 AND icms.mat_origem = tmp.mat_origem;
 
             op_ins_cnt := SQL%ROWCOUNT;
 
             COMMIT;
         END do_insert_02;
     BEGIN
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process (refresh_mvs) Is Running (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || 'START');
 
         $IF $$test_flg $THEN
             v_mv_name := 'MV_BRAZILSYSTAXICMS_FINAL_TEST';
         $ELSE
             v_mv_name := 'MV_BRAZILSYSTAXICMS_FINAL';
         $END
 
         v_index_name := 'idx_' || lower(v_mv_name) || '_01';
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => v_index_name,
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEX (' || v_index_name || ')');
 
         v_index_name := 'idx_' || lower(v_mv_name) || '_02';
 
         pkg_db_util.drop_object
         (
             ip_owner       => USER,
             ip_object_name => v_index_name,
             ip_object_type => 'INDEX',
             ip_exec_flg    => TRUE    
         );
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- DROP INDEX (' || v_index_name || ')');
 
 /*
 -------------------------------------------
 -- Carl V Singer 2024-07-08 @15:00       --
 -------------------------------------------
 -- Mat. view MV_BRAZILSYSTAXICMS_FINAL has been converted into a regualar table in order to (try to) avoid
 -- the following error:
 --
 --    ORA-12008: error in materialized view or zonemap refresh path
 --     |
 --     +--> ORA-01652: unable to extend temp segment by 128 in tablespace TEMP
 --
 -- It has not been determined why this problem is occurring other than the possibility
 -- that more rows are having to be processed (BRAZILSYSTAXRULES now has more than 300M rows).
 */
 
         pkg_db_util.do_sql (ip_sql => 'TRUNCATE TABLE mv_brazilsystaxicms_final');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- TRUNCATE TABLE mv_brazilsystaxicms_final');
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO mv_brazilsystaxicms_final (MULTIPLE ROWS)');
 
         do_insert_01(op_ins_cnt => v_ins_cnt);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- [' || v_ins_cnt || '] rows inserted');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- INSERT INTO mv_brazilsystaxicms_final (SINGLE ROW)');
 
         do_insert_02(op_ins_cnt => v_ins_cnt);
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- [' || v_ins_cnt || '] rows inserted');
 
 --        dbms_mview.refresh
 --        (
 --            list           => v_mv_name, 
 --            method         => 'C',
 --            atomic_refresh => FALSE
 --        );
 --
 --        fn_insert_message_02(in_messagetext => v_prefix_str || '-- MV REFRESH (' || v_mv_name || ')');
 
 -------------------------------------------
 -- Carl V Singer 2024-07-08 @15:00 (END) --
 -------------------------------------------
 
         <<create_index_01>>
         BEGIN
             EXECUTE IMMEDIATE 'CREATE BITMAP INDEX idx_' || lower(v_mv_name) || '_01 ON ' || lower(v_mv_name) || ' (keep_ind) TABLESPACE DMCDI_INDEX';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX');
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END create_index_01;
 
         <<create_index_02>>
         BEGIN
             EXECUTE IMMEDIATE 'CREATE INDEX idx_' || lower(v_mv_name) || '_02 ON ' || lower(v_mv_name) || ' (hash_str) TABLESPACE DMCDI_INDEX';
 
             fn_insert_message_02(in_messagetext => v_prefix_str || '-- CREATE INDEX');
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END create_index_02;
 
         <<gen_stats>>
         BEGIN
             dbms_stats.gather_table_stats(ownname => USER, tabname => v_mv_name, cascade => TRUE);
         EXCEPTION
         WHEN OTHERS THEN
             NULL;
         END gen_stats;
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- GATHER STATS');
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         --send_email (ip_subject_text => 'ICMS TaxRule Consolidation Process Has ended (eom)');
     EXCEPTION
     WHEN OTHERS THEN
         --send_email (ip_subject_text => 'ERROR: ICMS TaxRule Consolidation Process (refresh_mvs) (eom)');
 
         fn_insert_message_02(in_messagetext => v_prefix_str || '-- ERROR');
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Error:' || chr(10) || SQLERRM);
         fn_insert_message_02(in_messagetext => v_prefix_str || '---- Backtrace:' || chr(10) || dbms_utility.format_error_backtrace);
         fn_insert_message_02(in_messagetext => v_prefix_str || 'END');
 
         RAISE;
     END refresh_mvs;
 
     PROCEDURE toggle_debug
     (
         ip_debug_flg IN BOOLEAN DEFAULT FALSE,
         ip_query_str IN CLOB    DEFAULT NULL
     )
     IS
         v_return INTEGER;
     BEGIN
         IF (ip_debug_flg AND (ip_query_str IS NOT NULL)) THEN
             BEGIN
                 INSERT INTO tmp_clob_store
                 (
                     store_name,
                     store_contents
                 )
                 VALUES
                 (
                     'icms_consolidate_query',
                     ip_query_str
                 );
             EXCEPTION
             WHEN DUP_VAL_ON_INDEX THEN
                 UPDATE tmp_clob_store SET
                     store_contents = ip_query_str
                 WHERE
                     store_name = 'icms_consolidate_query';
             END;
 
             COMMIT;
         ELSIF (ip_debug_flg AND (ip_query_str IS NULL)) THEN
             raise_application_error(-20000, 'Must provide a query string when entering DBEUG mode');
         ELSE
             DELETE FROM tmp_clob_store
             WHERE
                 store_name = 'icms_consolidate_query';
 
             COMMIT;
         END IF;
 
         /*
         ** Make sure that the cursor for the query for ICMS tax rule consolidation does NOT get pinned in the shared pool.
         **
         ** This SHOULD help with the situation where if there is a change in the ICMS_PRIORITY table,
         ** the changes will always be incorporated with the execution of this function.
         */
         v_return := f_invalidate_object (USER, 'FMAC_ICMS_MAX_RATE_SQL', 'FUNCTION');
         v_return := f_invalidate_object (USER, 'FMAC_GEN_BRAZILICMS_DATA_SQL', 'FUNCTION');
     END toggle_debug;
 END pkg_icms_consolidation; 