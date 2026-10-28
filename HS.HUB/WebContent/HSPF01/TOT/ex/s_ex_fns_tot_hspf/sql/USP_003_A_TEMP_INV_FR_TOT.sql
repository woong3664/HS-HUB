CREATE OR REPLACE
PROCEDURE USP_003_A_TEMP_INV_FR_TOT
                            (
                                    V_COMP_ID           IN VARCHAR,
                                    V_TYPE              IN VARCHAR,
                                    V_INV_NO            IN VARCHAR,
                                    V_TEMP_GL_NO        IN VARCHAR,
                                    V_BP_TYPE           IN VARCHAR,
                                    V_DEPT_CD           IN VARCHAR,
                                    V_TEMP_GL_DT        IN DATE,
                                    V_USR_ID            IN VARCHAR,
                                    RC1 OUT SYS_REFCURSOR
                            )
IS
/* =========================================================================================
 * USP_003_A_TEMP_INV_FR_TOT : 수출비용마감(S_EX_FNS_TOT_HSPF) ERP 결의전표 생성/취소
 *
 * 2026-07-31 : 화승ERP(UniERP) 송신 로직 추가  [ERP-IF-1 ~ 6]
 *   USP_003_A_TEMP_CH_FR_TOT(수입 부대비용) 구조를 수출비용(INV) 기준으로 이식.
 *
 *     1) TB_FI_UNI_SLIPH_SEND     : 본 프로시저에서 직접 INSERT (로컬 + @IF_LINK)   [ERP-IF-4]
 *     2) TB_FI_UNI_SLIPD_SEND     : USP_003_A_ERP_GL_ITEM 내부에서 INSERT           [ERP-IF-5]
 *     3) TB_FI_UNI_SLIP_MGMT_SEND : USP_003_A_ERP_GL_DTL  내부에서 INSERT           [ERP-IF-5]
 *
 *   전표번호 채번 : 부대비용/매입성 이므로 'PO' prefix (CH 와 동일). 매출(BN/EB)은 'SO'.
 *   기존 A_TEMP_GL / A_TEMP_GL_ITEM / A_TEMP_GL_DTL(레거시 전표) 로직은 1줄도 건드리지 않음.
 *   ERP 분개는 레거시 분개와 1:1 로 붙여서 ITEM_SEQ 를 동일하게 유지 -> 대사(reconcile) 용이.
 *
 * ★ 선행필요 (DDL)
 *     ALTER TABLE S_INV_TEMP_TG_HSPF ADD (ERP_GL_NO VARCHAR(30));
 *       - 취소(D) / 추적을 위해 ERP 전표번호를 매핑테이블에 보관.
 *       - USP_003_A_TEMP_EB_FR_TOT 가 S_BL_HDR_TOT_HSPF 에 ERP_GL_NO 를 추가한 것과 동일 방식.
 *
 * ★ 선행필요 (데이터)
 *     A_ACCT_ERP_MAPP 의 ACCT_CD='5436501'(수출해상보험) 은 ERP_ACCT_CD 가 NULL 임.
 *       -> BP_TYPE='B'(보험사) 전표의 TB_FI_UNI_SLIPD_SEND.ACCOUNT_CD 가 NULL 로 송신됨. 등록 필요.
 *     (5420755 -> 52020399 / 1111401 -> 11090303 / 2110601 -> 21010201 은 매핑 존재)
 *
 * ★ TODO (재무팀 확정 후 상수만 교체)
 *     - V_ERP_TAX_CD_ZERO : 영세율 매입 세금코드. 미확정이라 NULL 로 둠.
 *                           (과세 매입은 CH/BN/IV 와 동일하게 'SVAT11' 사용)
 *     - SLIPH 의 SLIP_FG='06' / SLIP_TP='03' / AUTO_LEDGER_TP='105' /
 *       INTERFACE_TP='EX' / PO_SO_TP='1' / TRADE_TP='1' 은 CH(부대비용) 값을 그대로 사용.
 *     - 수출비용에는 결제방법/결제예정일 입력항목이 없어 PAY_MTH_CD / PAYMENT_PLAN_DT 는 NULL.
 * ========================================================================================= */
        V_COST_CD       VARCHAR(10);
        V_ITEM_SEQ      INT;
        V_IV_TYPE       VARCHAR(3);
        V_BP_CD         VARCHAR(10);
        V_LOADING_DT    DATE;
        V_XCH_RATE      NUMBER(18, 6);
        V_BL_DOC_NO     VARCHAR(30);
        V_BL_NO         VARCHAR(30);
        V_AUTO_DATE     DATE;
        V_PUREFIX_CD    VARCHAR(5);
        V_RET_VAL2      VARCHAR(30);
        V_TEMP_GL_NO2   VARCHAR(30);
        V_ORG_CHANGE_ID VARCHAR(10);
        V_INTERNAL_CD   VARCHAR(10);
        --V_DEPT_CD       VARCHAR(10);
        V_DOC_AMT       NUMBER(18, 6);
        V_LOC_AMT       NUMBER(18, 6);
        V_TOT_AMT       NUMBER(18, 6);
        V_CUR           VARCHAR(10);
        V_CR_ACCT_NO    VARCHAR(10);
        V_ITEM_DESC     VARCHAR(100);
        V_LC_DOC_NO     VARCHAR(30);
        V_QTY           NUMBER(18, 6);
        V_ITEM_CD       VARCHAR(30);
        V_ITEM_NM       VARCHAR(50);
        V_ITEM_CNT      INT;
        V_PAY_METH      VARCHAR(10);
        V_BPREGNO       VARCHAR(30);
        V_PO_NO         VARCHAR(30);
        V_COST_CD2      VARCHAR(30);
        V_CNT           INT;
        V_CNT2          INT;
        V_CNT3          INT;
        V_FILE_CNT      INT;
        V_I             INT;
        V_I_GLO         INT;
        V_PRM_TOT_AMT   NUMBER(18,6);
        V_INS_BP_CD     VARCHAR(10);
        V_FORW_BP_CD    VARCHAR(10);
        V_LINE_CD       VARCHAR(10);
        V_BP_ALIAS      VARCHAR(30);
        V_EMP_NO        VARCHAR(30);
        V_GLO_TOT_AMT   NUMBER(18,6);
        V_GLO_GL_NO     VARCHAR(30);
        V_ITEM_GLO_DESC VARCHAR(100);
        V_FOB_VAT_AMT   NUMBER(18,6);
        V_FOB_FEES_AMT  NUMBER(18,6);
        V_GMTS_BP_CD    VARCHAR(10);
        V_S_BP_CD       VARCHAR(10);
        V_BP_REGNO      VARCHAR(30);
        V_DEPT_CD2      VARCHAR(10);

        /* ================== [ERP-IF] 화승ERP 송신용 추가 변수 ================== */
        V_ERP_GL_NO             VARCHAR(30);        /* ERP 전표번호 (PO prefix)            */
        V_ERP_DEPT_CD           VARCHAR(10);        /* ERP 부서코드                        */
        V_ERP_DEPT_NM           VARCHAR(50);        /* ERP 부서명                          */
        V_ERP_COST_CD           VARCHAR(10);        /* ERP 코스트센터                      */
        V_ERP_EMP_NO            VARCHAR(10);        /* ERP 기표자 사번                     */
        V_ERP_BP_CD             VARCHAR(10);        /* 라인별 ERP 거래처코드               */
        V_ERP_BP_NM             VARCHAR(100);       /* 라인별 ERP 거래처명                 */
        V_ERP_CR_BP_CD          VARCHAR(10);        /* 대변(헤더) ERP 거래처코드           */
        V_ERP_CR_BP_NM          VARCHAR(100);       /* 대변(헤더) ERP 거래처명             */
        V_ERP_REMARKS           VARCHAR(300);       /* SLIPH.REMARKS                       */
        V_ERP_TRADE_AMT         NUMBER(18,6);       /* SLIPH.TRADE_AMT / CALC_AMT          */
        V_ERP_SEND_YN           VARCHAR(1);         /* 'Y' 일때만 SLIPH 송신               */
        V_FI_UNI_SLIPH_RECV_KEY NUMBER;

        /* 세금코드 : 과세매입은 CH/BN/IV 와 동일. 영세매입은 재무팀 확정 전이라 NULL. */
        V_ERP_TAX_CD_TAX        VARCHAR(10) := 'SVAT11';
        V_ERP_TAX_CD_TAX_NM     VARCHAR(50) := '전자_과세 (매입)';
        V_ERP_TAX_CD_ZERO       VARCHAR(10) := NULL;          /* ★TODO(재무팀) 영세매입 세금코드 */
        V_ERP_TAX_CD_ZERO_NM    VARCHAR(50) := '전자_영세 (매입)';
        /* ====================================================================== */
BEGIN
        /*전표번호 채번*/
        IF V_TYPE='IF' THEN

            SELECT CASE WHEN V_BP_TYPE='A' THEN LAST_DAY(V_TEMP_GL_DT)
            WHEN V_BP_TYPE='B' THEN NVL(INS_CFM_DT,CFM_DT)
            WHEN V_BP_TYPE='C' THEN LAST_DAY(ED_DT)
            WHEN V_BP_TYPE='G' THEN LAST_DAY(ETD) END
            INTO V_AUTO_DATE
            FROM S_INV_PT_HDR_TOT_HSPF
            WHERE INV_NO = V_INV_NO
            AND COMP_ID = V_COMP_ID;

            /*V_AUTO_DATE  := SYSDATE;*/
            V_PUREFIX_CD := 'TG';
            /* USP_CREATE_AUTO_NO_HSPF (V_COMP_ID, V_AUTO_DATE, V_PUREFIX_CD, V_PUREFIX_CD, V_USR_ID, V_RET_VAL2) ; */
            USP_CREATE_ERP_AUTO_NO(V_AUTO_DATE,V_PUREFIX_CD,V_PUREFIX_CD,V_USR_ID,V_RET_VAL2);
            V_TEMP_GL_NO2 :=V_RET_VAL2;

            OPEN RC1 FOR
            SELECT V_TEMP_GL_NO2 V_TEMP_GL_NO, TO_CHAR(V_AUTO_DATE,'YYYY-MM-DD') V_TEMP_GL_DT FROM DUAL;

        END IF;

        /*메핑테이블에 인서트*/
        IF V_TYPE = 'U' THEN
            INSERT INTO S_INV_TEMP_TG_HSPF
            ( COMP_ID, TEMP_GL_NO, BP_TYPE, INV_NO, TEMP_GL_DT
            , INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT, LINE_CD )   /* ERP_GL_NO 는 [ERP-IF-6] 에서 UPDATE */
            SELECT V_COMP_ID, V_TEMP_GL_NO, V_BP_TYPE, V_INV_NO, TO_CHAR(V_TEMP_GL_DT,'YYYY-MM-DD'), V_USR_ID, SYSDATE, V_USR_ID, SYSDATE, ''
            FROM DUAL;

        END IF;

        /*전표생성*/
        IF V_TYPE='I' THEN
        V_DEPT_CD2 := UFN_GET_DEPT_CD(V_DEPT_CD,V_TEMP_GL_DT);

/* ======== [ERP-IF-1] 화승ERP 전표번호 채번 (부대비용/매입 : PO prefix) ======== */
        V_ERP_SEND_YN := 'N';
        V_ERP_GL_NO   := 'NO';
        V_AUTO_DATE   := V_TEMP_GL_DT;
        V_PUREFIX_CD  := 'PO';
        USP_CREATE_AUTO_NO_HSPF ('CORP', V_AUTO_DATE, V_PUREFIX_CD, V_PUREFIX_CD, V_USR_ID, V_RET_VAL2);
        V_ERP_GL_NO   := V_RET_VAL2;

/* ======== [ERP-IF-2] 화승ERP 부서 / 코스트센터 매칭 ======== */
        V_ERP_DEPT_CD := '';
        V_ERP_COST_CD := '';
        V_ERP_DEPT_NM := '';
        BEGIN
                SELECT ERP_DEPT_CD, COST_DEPT_CD, DEPT_NM
                INTO   V_ERP_DEPT_CD, V_ERP_COST_CD, V_ERP_DEPT_NM
                FROM   B_DEPT_HSPF
                WHERE  COMP_ID = V_COMP_ID
                AND    DEPT_CD = V_DEPT_CD2;
        EXCEPTION WHEN NO_DATA_FOUND THEN
                /* MRO 등 부서마스터 미등록 법인은 HSN 기준으로 재조회 */
                BEGIN
                        SELECT ERP_DEPT_CD, COST_DEPT_CD, DEPT_NM
                        INTO   V_ERP_DEPT_CD, V_ERP_COST_CD, V_ERP_DEPT_NM
                        FROM   B_DEPT_HSPF
                        WHERE  COMP_ID = 'HSN'
                        AND    DEPT_CD = V_DEPT_CD2;
                EXCEPTION WHEN NO_DATA_FOUND THEN
                        V_ERP_DEPT_CD := NULL;
                        V_ERP_COST_CD := NULL;
                        V_ERP_DEPT_NM := NULL;
                END;
        END;

/* ======== [ERP-IF-3] 기표자 ERP 사번 ======== */
        BEGIN
                SELECT NVL(ERP_EMP_NO, EMP_NO)
                INTO   V_ERP_EMP_NO
                FROM   Z_USR_INFO_HSPF
                WHERE  COMP_ID = V_COMP_ID
                AND    USR_ID  = V_USR_ID;
        EXCEPTION WHEN OTHERS THEN
                V_ERP_EMP_NO := NULL;
        END;
/* ============================================================================= */

        /*관세법인전표생성*/
                IF V_BP_TYPE='C' THEN

                --V_DEPT_CD := '3111';
                V_COST_CD := 'A113';
                V_ITEM_DESC  :=TO_CHAR(V_TEMP_GL_DT,'FMMM')||'월 수출통관수수료';
                V_CR_ACCT_NO :='2110601';

                SELECT ORG_CHANGE_ID, INTERNAL_CD
                INTO   V_ORG_CHANGE_ID, V_INTERNAL_CD
                FROM   B_ACCT_DEPT
                WHERE  ORG_CHANGE_ID IN
                       (
                              SELECT MAX(ORG_CHANGE_ID)
                              FROM   B_ACCT_DEPT
                              WHERE  ORG_CHANGE_DT<=V_TEMP_GL_DT
                       )
                AND    DEPT_CD=V_DEPT_CD2;

                SELECT SUM(CASE WHEN NVL(B.FOB_LOC_AMT,0)=0 THEN 0 ELSE (CASE WHEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 > 12000
                THEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 ELSE 12000 END) END),
                SUM(CASE WHEN NVL(B.FOB_LOC_AMT,0)=0 THEN 0 ELSE (CASE WHEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 > 12000
                THEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1) ELSE 1200 END) END), B.GMTS_BP_CD/*, B.S_BP_CD, MAX(A.LINE_CD)*/,C.BP_REGNO
                INTO    V_FOB_FEES_AMT, V_FOB_VAT_AMT, V_GMTS_BP_CD/*, V_S_BP_CD, V_LINE_CD2*/, V_BP_REGNO
                FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                ON A.COMP_ID = B.COMP_ID
                AND A.INV_NO = B.INV_NO
                LEFT OUTER JOIN B_BIZ_HSPF C
                ON B.GMTS_BP_CD = C.BP_CD
                AND B.COMP_ID = C.COMP_ID
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO
                GROUP BY A.COMP_ID, A.TEMP_GL_NO, B.GMTS_BP_CD/*, B.S_BP_CD*/, C.BP_REGNO;

                INSERT
                INTO   A_TEMP_GL
                       (
                              COMP_ID, TEMP_GL_NO, TEMP_GL_DT, GL_NO, BIZ_AREA_CD, ORG_CHANGE_ID,
                              DEPT_CD, COST_CD, REF_NO, ISSUED_DT, GL_TYPE, GL_INPUT_TYPE,
                              CR_AMT, CR_LOC_AMT, DR_AMT, DR_LOC_AMT, CONF_FG, TEMP_GL_DESC,
                              HQ_BRCH_FG, HQ_BRCH_NO, INTERNAL_CD, INSRT_USER_ID, INSRT_DT, UPDT_USER_ID,
                              UPDT_DT, PROJECT_NO, DIST_TYPE, ATTACH_CNT, TRANS_TYPE, GAAP_GROUP_CD,
                              OLD_GL_NO, OLD_GL_DT
                       )
                SELECT V_COMP_ID, V_TEMP_GL_NO, V_TEMP_GL_DT, NULL, 'UB01', V_ORG_CHANGE_ID,
                       V_DEPT_CD2, V_COST_CD, V_TEMP_GL_NO, V_TEMP_GL_DT, '03', 'TG',
                       V_FOB_FEES_AMT+V_FOB_VAT_AMT, V_FOB_FEES_AMT+V_FOB_VAT_AMT, V_FOB_FEES_AMT+V_FOB_VAT_AMT,
                       V_FOB_FEES_AMT+V_FOB_VAT_AMT, 'C', '',
                       '', '', V_INTERNAL_CD, V_USR_ID, SYSDATE, V_USR_ID,
                       SYSDATE, '', '', 0, NULL, NULL,
                       '', ''
                FROM   DUAL;

                /* [ERP-IF] 세금계산서 발행처(관세법인) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_CR_BP_CD, V_ERP_CR_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = V_GMTS_BP_CD;

                V_ERP_REMARKS   := V_ITEM_DESC;
                V_ERP_SEND_YN   := 'Y';

                V_I := 1;

                FOR INV_LIST IN
                                (
                        SELECT SUM(CASE WHEN NVL(B.FOB_LOC_AMT,0)=0 THEN 0 ELSE (CASE WHEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 > 12000
                                THEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 ELSE 12000 END) END) FOB_FEES_AMT,
                                SUM(CASE WHEN NVL(B.FOB_LOC_AMT,0)=0 THEN 0 ELSE (CASE WHEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1)*10 > 12000
                                THEN FLOOR(NVL(B.FOB_LOC_AMT,0)*0.0004*0.1) ELSE 1200 END) END) FOB_VAT_AMT, B.S_BP_CD, MAX(A.LINE_CD) LINE_CD
                        FROM S_INV_TEMP_TG_HSPF A
                        LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                        ON A.COMP_ID = B.COMP_ID
                        AND A.INV_NO = B.INV_NO
                        WHERE A.COMP_ID = V_COMP_ID
                        AND A.TEMP_GL_NO = V_TEMP_GL_NO
                        GROUP BY A.COMP_ID, A.TEMP_GL_NO, B.S_BP_CD
                                )
                                LOOP

                /* [ERP-IF] 화주(S_BP_CD) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_BP_CD, V_ERP_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = INV_LIST.S_BP_CD;

                /* 결의 전표 상세 등록*/
                /*차변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', INV_LIST.FOB_FEES_AMT, INV_LIST.FOB_FEES_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출통관수수료 (ERP 분개) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.FOB_FEES_AMT, INV_LIST.FOB_FEES_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);  /* 코스트센터   */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);  /* 고객사       */
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '344', 'EXP-C', '수출통관수수료', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 (CH 도 주석) */
/* ------------------------------------------------- */

                V_I := V_I +1;

                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'A', INV_LIST.FOB_VAT_AMT, INV_LIST.FOB_VAT_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_GMTS_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'V1', INV_LIST.FOB_FEES_AMT, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'V2', TO_CHAR(V_TEMP_GL_DT,'YYYY-MM-DD'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'V4', 'A', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'V5', 'TX1', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 5, 'V6', V_GMTS_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 6, 'V8', INV_LIST.FOB_VAT_AMT, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 7, 'BN2', V_BP_REGNO, V_USR_ID);
                /* 결의 전표 상세 등록*/

/* ---- [ERP-IF-5] 차변 부가세대급금 (ERP 분개 / 과세매입) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.FOB_VAT_AMT, INV_LIST.FOB_VAT_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,      V_ERP_DEPT_NM,        V_USR_ID);  /* 코스트센터   */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD,     V_ERP_CR_BP_NM,       V_USR_ID);  /* 고객사       */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '105', V_ERP_TAX_CD_TAX,   V_ERP_TAX_CD_TAX_NM,  V_USR_ID);  /* 세금코드     */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 4, '030', '',                 INV_LIST.FOB_FEES_AMT,V_USR_ID);  /* 공급가액     */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 5, '069', '',                 INV_LIST.FOB_VAT_AMT, V_USR_ID);  /* 세액         */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 6, '019', '',                 TO_CHAR(V_TEMP_GL_DT,'YYYYMMDD'), V_USR_ID); /* 계산서일자 */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 7, '209', '',                 V_BP_REGNO,           V_USR_ID);  /* 사업자번호   */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 8, '120', 'A',                '과세',               V_USR_ID);  /* 과세구분     */
/* ---------------------------------------------------------- */

                V_I := V_I +1;
                V_LINE_CD := INV_LIST.LINE_CD;

                END LOOP;

                /*대변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', V_FOB_VAT_AMT+V_FOB_FEES_AMT, V_FOB_VAT_AMT+V_FOB_FEES_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_GMTS_BP_CD, V_TEMP_GL_NO,V_LINE_CD,V_USR_ID);

                /*대변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'BP', V_GMTS_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'BPN', '', V_USR_ID);

/* ---- [ERP-IF-5] 대변 미지급금 (ERP 분개) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', V_FOB_VAT_AMT+V_FOB_FEES_AMT, V_FOB_VAT_AMT+V_FOB_FEES_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,  V_ERP_DEPT_NM,  V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD, V_ERP_CR_BP_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '023', '',             V_TEMP_GL_NO,   V_USR_ID);  /* 청구서번호 */
/* -------------------------------------------- */

                OPEN RC1 FOR
                SELECT '' FILE_NAME,'' FILE_IN_SYSTEM_NM,V_TEMP_GL_NO TEMP_GL_NO, EMP_NO
                FROM Z_USR_INFO_HSPF
                WHERE COMP_ID = V_COMP_ID
                AND USR_ID = V_USR_ID;

            END IF;

        /*보험사전표생성*/
                IF V_BP_TYPE = 'B' THEN

                IF V_DEPT_CD2 = '3111' THEN
                                V_COST_CD := 'A113';
                ELSIF V_DEPT_CD2 = '3112' THEN
                                V_COST_CD := 'A115';
                ELSIF V_DEPT_CD2 = '3114' THEN
                                V_COST_CD := 'A400';
                ELSIF V_DEPT_CD2 = '3113' THEN
                                V_COST_CD := 'A400';
                ELSIF V_DEPT_CD2 = '7101' THEN
                                V_COST_CD := 'A300';
                        END IF;

                        --V_DEPT_CD := '3111';
                --V_COST_CD := 'A113';
                V_ITEM_DESC  :='수출해상보험';
                V_CR_ACCT_NO :='2110601';

                SELECT ORG_CHANGE_ID, INTERNAL_CD
                INTO   V_ORG_CHANGE_ID, V_INTERNAL_CD
                FROM   B_ACCT_DEPT
                WHERE  ORG_CHANGE_ID IN
                       (
                              SELECT MAX(ORG_CHANGE_ID)
                              FROM   B_ACCT_DEPT
                              WHERE  ORG_CHANGE_DT<=V_TEMP_GL_DT
                       )
                AND    DEPT_CD=V_DEPT_CD2;

                SELECT /*SUM(D.DOC_AMT), SUM(D.LOC_AMT),*/ SUM(B.PRM_AMT), INS_BP_CD
                INTO   /*V_DOC_AMT, V_LOC_AMT,*/ V_PRM_TOT_AMT, V_INS_BP_CD
                FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                ON A.COMP_ID = B.COMP_ID
                AND A.INV_NO = B.INV_NO
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO
                GROUP BY A.COMP_ID, A.TEMP_GL_NO, B.INS_BP_CD;

                INSERT
                INTO   A_TEMP_GL
                       (
                              COMP_ID, TEMP_GL_NO, TEMP_GL_DT, GL_NO, BIZ_AREA_CD, ORG_CHANGE_ID,
                              DEPT_CD, COST_CD, REF_NO, ISSUED_DT, GL_TYPE, GL_INPUT_TYPE,
                              CR_AMT, CR_LOC_AMT, DR_AMT, DR_LOC_AMT, CONF_FG, TEMP_GL_DESC,
                              HQ_BRCH_FG, HQ_BRCH_NO, INTERNAL_CD, INSRT_USER_ID, INSRT_DT, UPDT_USER_ID,
                              UPDT_DT, PROJECT_NO, DIST_TYPE, ATTACH_CNT, TRANS_TYPE, GAAP_GROUP_CD,
                              OLD_GL_NO, OLD_GL_DT
                       )
                SELECT V_COMP_ID, V_TEMP_GL_NO, V_TEMP_GL_DT, NULL, 'UB01', V_ORG_CHANGE_ID,
                       V_DEPT_CD2, V_COST_CD, V_TEMP_GL_NO, V_TEMP_GL_DT, '03', 'TG',
                       V_PRM_TOT_AMT, V_PRM_TOT_AMT, V_PRM_TOT_AMT, V_PRM_TOT_AMT, 'C', V_ITEM_DESC,
                       '', '', V_INTERNAL_CD, V_USR_ID, SYSDATE, V_USR_ID,
                       SYSDATE, '', '', 0, NULL, NULL,
                       '', ''
                FROM   DUAL;

                /* [ERP-IF] 보험사 ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_CR_BP_CD, V_ERP_CR_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = V_INS_BP_CD;

                V_ERP_REMARKS := V_ITEM_DESC;
                V_ERP_SEND_YN := 'Y';

                V_I := 1;

                FOR INV_LIST IN
                                (
                        SELECT A.INV_NO, B.INVOICE_NO, D.DOC_AMT
                    /*, C.CUR, C.XCHG_RT*/, B.PRM_RATES, B.PRM_AMT, B.S_BP_CD, B.INS_BP_CD, A.LINE_CD
                                                FROM S_INV_TEMP_TG_HSPF A
                        LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                        ON A.COMP_ID = B.COMP_ID
                        AND A.INV_NO = B.INV_NO
                    LEFT OUTER JOIN (SELECT SUM(DOC_AMT) DOC_AMT,INV_NO,COMP_ID
                    FROM S_INV_PT_DTL_TOT_HSPF GROUP BY INV_NO, COMP_ID) D
                    ON B.COMP_ID = D.COMP_ID
                    AND B.INV_NO = D.INV_NO
                    WHERE A.TEMP_GL_NO = V_TEMP_GL_NO
                    AND A.COMP_ID = V_COMP_ID
                                )
                                LOOP

                /* [ERP-IF] 화주(S_BP_CD) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_BP_CD, V_ERP_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = INV_LIST.S_BP_CD;

                /* 결의 전표 상세 등록*/
                /*차변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '5436501', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', INV_LIST.PRM_AMT, INV_LIST.PRM_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'B5', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'F9', TO_CHAR(V_TEMP_GL_DT,'YYYY.MM'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'B6', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 5, 'B7', INV_LIST.DOC_AMT, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 6, 'B2', to_char(INV_LIST.PRM_RATES,'FM9990D99'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 7, 'F2', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 8, 'LC', INV_LIST.INVOICE_NO, V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출해상보험료 (ERP 분개) ----
 *  ★ A_ACCT_ERP_MAPP 에 5436501 의 ERP_ACCT_CD 등록 전까지 ACCOUNT_CD 가 NULL 로 나감 */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '5436501', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.PRM_AMT, INV_LIST.PRM_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM,  V_USR_ID);  /* 코스트센터   */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,    V_USR_ID);  /* 고객사       */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '102', '',            INV_LIST.INVOICE_NO, V_USR_ID); /* INVOICE NO */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 4, '033', '',            INV_LIST.DOC_AMT,    V_USR_ID); /* 부보금액   */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 5, '056', '',            TO_CHAR(INV_LIST.PRM_RATES,'FM9990D99'), V_USR_ID); /* 보험요율 */
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 6, '215', '',            TO_CHAR(V_TEMP_GL_DT,'YYYYMMDD'), V_USR_ID); /* 발생일자 */
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 7, '344', 'EXP-I', '수출해상보험', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* -------------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                                V_LINE_CD := INV_LIST.LINE_CD;
                        END LOOP;

                /*대변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', V_PRM_TOT_AMT, V_PRM_TOT_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_INS_BP_CD, V_TEMP_GL_NO,V_LINE_CD,V_USR_ID);

                /*대변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'BP', V_INS_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'BPN', '', V_USR_ID);

/* ---- [ERP-IF-5] 대변 미지급금 (ERP 분개) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', V_PRM_TOT_AMT, V_PRM_TOT_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,  V_ERP_DEPT_NM,  V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD, V_ERP_CR_BP_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '023', '',             V_TEMP_GL_NO,   V_USR_ID);
/* -------------------------------------------- */

                OPEN RC1 FOR
                SELECT FILE_NAME,FILE_IN_SYSTEM_NM, V_TEMP_GL_NO TEMP_GL_NO, C.EMP_NO FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_BL_DOC_FILE_TOT_HSPF B
                ON A.INV_NO = B.INV_NO
                AND A.COMP_ID = B.COMP_ID
                AND B.DOC_TYPE = 'INS'
                LEFT OUTER JOIN Z_USR_INFO_HSPF C
                ON C.COMP_ID = V_COMP_ID
                AND C.USR_ID = V_USR_ID
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO;

            END IF;

        /*포워더전표생성*/
            IF V_BP_TYPE = 'A' THEN
                        SELECT C.BP_ALIAS,B.FORW_BP_CD INTO V_BP_ALIAS, V_FORW_BP_CD
                        FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                ON A.COMP_ID = B.COMP_ID
                AND A.INV_NO = B.INV_NO
                LEFT OUTER JOIN S_INV_BIZ_HSPF C
                ON B.COMP_ID = C.COMP_ID
                AND B.FORW_BP_CD = C.BP_CD
                AND C.BP_TYPE = V_BP_TYPE
                        WHERE TEMP_GL_NO = V_TEMP_GL_NO
                        AND A.COMP_ID = V_COMP_ID
                        GROUP BY A.COMP_ID, TEMP_GL_NO, B.FORW_BP_CD, C.BP_ALIAS;

                --V_DEPT_CD := '3111';
                V_COST_CD := 'A113';
                V_ITEM_DESC  :='수출제경비('||TO_CHAR(V_TEMP_GL_DT,'FMMM')||'월 '||V_BP_ALIAS||')';
                V_CR_ACCT_NO :='2110601';

                SELECT ORG_CHANGE_ID, INTERNAL_CD
                INTO   V_ORG_CHANGE_ID, V_INTERNAL_CD
                FROM   B_ACCT_DEPT
                WHERE  ORG_CHANGE_ID IN
                       (
                              SELECT MAX(ORG_CHANGE_ID)
                              FROM   B_ACCT_DEPT
                              WHERE  ORG_CHANGE_DT<=V_TEMP_GL_DT
                       )
                AND    DEPT_CD=V_DEPT_CD2;

                SELECT SUM(NVL(C.TOT_AMT,0))
                INTO   V_TOT_AMT
                FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                ON A.COMP_ID = B.COMP_ID
                AND A.INV_NO = B.INV_NO
                LEFT OUTER JOIN S_EX_FNS_FORW_TOT_HSPF C
                ON A.COMP_ID = C.COMP_ID
                AND A.INV_NO = C.INV_NO
                AND A.TEMP_GL_DT = LAST_DAY(C.ETD)
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO
                GROUP BY A.COMP_ID, A.TEMP_GL_NO;

                INSERT
                INTO   A_TEMP_GL
                       (
                              COMP_ID, TEMP_GL_NO, TEMP_GL_DT, GL_NO, BIZ_AREA_CD, ORG_CHANGE_ID,
                              DEPT_CD, COST_CD, REF_NO, ISSUED_DT, GL_TYPE, GL_INPUT_TYPE,
                              CR_AMT, CR_LOC_AMT, DR_AMT, DR_LOC_AMT, CONF_FG, TEMP_GL_DESC,
                              HQ_BRCH_FG, HQ_BRCH_NO, INTERNAL_CD, INSRT_USER_ID, INSRT_DT, UPDT_USER_ID,
                              UPDT_DT, PROJECT_NO, DIST_TYPE, ATTACH_CNT, TRANS_TYPE, GAAP_GROUP_CD,
                              OLD_GL_NO, OLD_GL_DT
                       )
                SELECT V_COMP_ID, V_TEMP_GL_NO, V_TEMP_GL_DT, NULL, 'UB01', V_ORG_CHANGE_ID,
                       V_DEPT_CD2, V_COST_CD, V_TEMP_GL_NO, V_TEMP_GL_DT, '03', 'TG',
                       V_TOT_AMT, V_TOT_AMT, V_TOT_AMT, V_TOT_AMT, 'C', '',
                       '', '', V_INTERNAL_CD, V_USR_ID, SYSDATE, V_USR_ID,
                       SYSDATE, '', '', 0, NULL, NULL,
                       '', ''
                FROM   DUAL;

                /* [ERP-IF] 포워더 ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_CR_BP_CD, V_ERP_CR_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = V_FORW_BP_CD;

                V_ERP_REMARKS := V_ITEM_DESC;
                V_ERP_SEND_YN := 'Y';

                V_I := 1;

                FOR INV_LIST IN
                                (
                        SELECT B.S_BP_CD, B.FORW_BP_CD, MAX(A.LINE_CD) LINE_CD,
                    SUM(C.ZERO_SUM) ZERO_SUM, SUM(C.VAT_SUM) VAT_SUM,
                    SUM(C.ETC) ETC, SUM(C.TAX_AMT) TAX_AMT, D.BP_REGNO
                                                FROM S_INV_TEMP_TG_HSPF A
                        LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                        ON A.COMP_ID = B.COMP_ID
                        AND A.INV_NO = B.INV_NO
                        LEFT OUTER JOIN (SELECT TOT_AMT,
                    (ROUND(NVL(ZERO_1,0)*XCHG_RT)+ROUND(NVL(ZERO_2,0)*XCHG_RT)+ROUND(NVL(ZERO_3,0)*XCHG_RT)
                    +ROUND(NVL(ZERO_6,0)*XCHG_RT)+ROUND(NVL(ZERO_8,0)*XCHG_RT)+ROUND(NVL(ZERO_9,0)*XCHG_RT)
                    +ROUND(NVL(ZERO_10,0)*XCHG_RT)+ROUND(NVL(ZERO_11,0)*XCHG_RT)+ROUND(NVL(ZERO_12,0)*XCHG_RT)
                    +ROUND(NVL(ZERO_13,0)*XCHG_RT)+ROUND(NVL(ZERO_14,0)*XCHG_RT)+ROUND(NVL(ZERO_15,0)*XCHG_RT)
                    +ROUND(NVL(ZERO_16,0)*XCHG_RT)+ZERO_4+ZERO_5+ZERO_7) ZERO_SUM,
                    (VAT_1+VAT_2+VAT_3+VAT_4+VAT_5+VAT_6+VAT_7+VAT_8+VAT_9) VAT_SUM, ETC, TAX_AMT, INV_NO, COMP_ID, ETD
                    FROM S_EX_FNS_FORW_TOT_HSPF) C
                        ON A.COMP_ID = C.COMP_ID
                        AND A.INV_NO = C.INV_NO
                    AND A.TEMP_GL_DT = LAST_DAY(C.ETD)
                    LEFT OUTER JOIN B_BIZ_HSPF D
                    ON B.COMP_ID = D.COMP_ID
                    AND B.FORW_BP_CD = D.BP_CD
                    WHERE A.TEMP_GL_NO = V_TEMP_GL_NO
                    AND A.COMP_ID = V_COMP_ID
                    GROUP BY B.S_BP_CD,B.FORW_BP_CD,D.BP_REGNO
                                )
                                LOOP

                /* [ERP-IF] 화주(S_BP_CD) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_BP_CD, V_ERP_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = INV_LIST.S_BP_CD;

                /* 결의 전표 상세 등록*/
                /*법인별 일반 수출비용 전표*/
                IF INV_LIST.VAT_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', INV_LIST.VAT_SUM, INV_LIST.VAT_SUM, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD,V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출제경비(과세분) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.VAT_SUM, INV_LIST.VAT_SUM, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '344', 'EXP-F', '수출제경비', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* ------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                END IF;

                /* 결의 전표 상세 등록*/
                /*법인별 영세 수출비용 전표*/
                IF INV_LIST.ZERO_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', INV_LIST.ZERO_SUM, INV_LIST.ZERO_SUM, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD,V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출제경비(영세분) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.ZERO_SUM, INV_LIST.ZERO_SUM, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '344', 'EXP-F', '수출제경비', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* ------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                END IF;

                IF INV_LIST.ZERO_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'C', 0, 0, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.FORW_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'V1', INV_LIST.ZERO_SUM, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'V2', TO_CHAR(V_TEMP_GL_DT,'YYYY-MM-DD'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'V4', 'C', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'V5', 'TX1', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 5, 'V6', INV_LIST.FORW_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 6, 'V8', 0, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 7, 'BN2', INV_LIST.BP_REGNO, V_USR_ID);

/* ---- [ERP-IF-5] 차변 부가세대급금 (영세매입 계산서) ----
 *  ★ V_ERP_TAX_CD_ZERO 미확정. 확정 전까지 세금코드 NULL 로 송신됨 */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', 0, 0, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,       V_ERP_DEPT_NM,        V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD,      V_ERP_CR_BP_NM,       V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '105', V_ERP_TAX_CD_ZERO,   V_ERP_TAX_CD_ZERO_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 4, '030', '',                  INV_LIST.ZERO_SUM,    V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 5, '069', '',                  0,                    V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 6, '019', '',                  TO_CHAR(V_TEMP_GL_DT,'YYYYMMDD'), V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 7, '209', '',                  INV_LIST.BP_REGNO,    V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 8, '120', 'C',                 '영세',               V_USR_ID);
/* ------------------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                END IF;

                IF INV_LIST.VAT_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'A', INV_LIST.TAX_AMT, INV_LIST.TAX_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.FORW_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'V1', INV_LIST.VAT_SUM, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'V2', TO_CHAR(V_TEMP_GL_DT,'YYYY-MM-DD'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'V4', 'A', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'V5', 'TX1', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 5, 'V6', INV_LIST.FORW_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 6, 'V8', INV_LIST.TAX_AMT, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 7, 'BN2', INV_LIST.BP_REGNO, V_USR_ID);

/* ---- [ERP-IF-5] 차변 부가세대급금 (과세매입 계산서) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.TAX_AMT, INV_LIST.TAX_AMT, V_ITEM_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,      V_ERP_DEPT_NM,        V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD,     V_ERP_CR_BP_NM,       V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '105', V_ERP_TAX_CD_TAX,   V_ERP_TAX_CD_TAX_NM,  V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 4, '030', '',                 INV_LIST.VAT_SUM,     V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 5, '069', '',                 INV_LIST.TAX_AMT,     V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 6, '019', '',                 TO_CHAR(V_TEMP_GL_DT,'YYYYMMDD'), V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 7, '209', '',                 INV_LIST.BP_REGNO,    V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 8, '120', 'A',                '과세',               V_USR_ID);
/* ------------------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                END IF;

                IF INV_LIST.ETC > 0 THEN /*AND INV_LIST.FORW_BP_CD <> '00452' THEN*/
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'A', INV_LIST.ETC, INV_LIST.ETC, '수출제경비(WFG)'
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD,V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출제경비(WFG) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.ETC, INV_LIST.ETC, '수출제경비(WFG)'
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '344', 'EXP-W', '수출제경비(WFG)', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* ---------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I := V_I + 1;
                END IF;

                                V_LINE_CD := INV_LIST.LINE_CD;
                        END LOOP;

                /*대변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', V_TOT_AMT, V_TOT_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_FORW_BP_CD, V_TEMP_GL_NO,V_LINE_CD, V_USR_ID);

                /*대변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 1, 'BP', V_FORW_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I, 2, 'BPN', '', V_USR_ID);

/* ---- [ERP-IF-5] 대변 미지급금 (ERP 분개) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', V_TOT_AMT, V_TOT_AMT
                , V_ITEM_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 1, '007', V_ERP_COST_CD,  V_ERP_DEPT_NM,  V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 2, '010', V_ERP_CR_BP_CD, V_ERP_CR_BP_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I, 3, '023', '',             V_TEMP_GL_NO,   V_USR_ID);
/* -------------------------------------------- */

                OPEN RC1 FOR
                SELECT '' FILE_NAME,'' FILE_IN_SYSTEM_NM,V_TEMP_GL_NO TEMP_GL_NO, EMP_NO
                FROM Z_USR_INFO_HSPF
                WHERE COMP_ID = V_COMP_ID
                AND USR_ID = V_USR_ID;
            END IF;

        /*글로비스전표생성*/
            IF V_BP_TYPE = 'G' THEN

                --V_DEPT_CD := '3111';
                V_COST_CD := 'A113';
                V_ITEM_GLO_DESC  :='수출제경비('||TO_CHAR(V_TEMP_GL_DT,'FMMM')||'월 글로비스)';
                V_CR_ACCT_NO :='2110601';

                SELECT ORG_CHANGE_ID, INTERNAL_CD
                INTO   V_ORG_CHANGE_ID, V_INTERNAL_CD
                FROM   B_ACCT_DEPT
                WHERE  ORG_CHANGE_ID IN
                       (
                              SELECT MAX(ORG_CHANGE_ID)
                              FROM   B_ACCT_DEPT
                              WHERE  ORG_CHANGE_DT<=V_TEMP_GL_DT
                       )
                AND    DEPT_CD=V_DEPT_CD2;

                SELECT SUM(NVL(D.TOT_AMT,0))
                INTO   V_GLO_TOT_AMT
                FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                ON A.COMP_ID = B.COMP_ID
                AND A.INV_NO = B.INV_NO
                LEFT OUTER JOIN S_EX_FNS_GLOBIS_TOT_HSPF D
                ON A.INV_NO = D.INV_NO
                AND A.COMP_ID = D.COMP_ID
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO
                GROUP BY A.COMP_ID, A.TEMP_GL_NO;

                IF V_GLO_TOT_AMT > 0 THEN

                INSERT
                INTO   A_TEMP_GL
                       (
                              COMP_ID, TEMP_GL_NO, TEMP_GL_DT, GL_NO, BIZ_AREA_CD, ORG_CHANGE_ID,
                              DEPT_CD, COST_CD, REF_NO, ISSUED_DT, GL_TYPE, GL_INPUT_TYPE,
                              CR_AMT, CR_LOC_AMT, DR_AMT, DR_LOC_AMT, CONF_FG, TEMP_GL_DESC,
                              HQ_BRCH_FG, HQ_BRCH_NO, INTERNAL_CD, INSRT_USER_ID, INSRT_DT, UPDT_USER_ID,
                              UPDT_DT, PROJECT_NO, DIST_TYPE, ATTACH_CNT, TRANS_TYPE, GAAP_GROUP_CD,
                              OLD_GL_NO, OLD_GL_DT
                       )
                SELECT V_COMP_ID, V_TEMP_GL_NO, V_TEMP_GL_DT, NULL, 'UB01', V_ORG_CHANGE_ID,
                       V_DEPT_CD2, V_COST_CD, V_TEMP_GL_NO, V_TEMP_GL_DT, '03', 'TG',
                       V_GLO_TOT_AMT, V_GLO_TOT_AMT, V_GLO_TOT_AMT, V_GLO_TOT_AMT, 'C', '',
                       '', '', V_INTERNAL_CD, V_USR_ID, SYSDATE, V_USR_ID,
                       SYSDATE, '', '', 0, NULL, NULL,
                       '', ''
                FROM   DUAL;

                /* [ERP-IF] 글로비스(00051) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_CR_BP_CD, V_ERP_CR_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = '00051';

                V_ERP_REMARKS := V_ITEM_GLO_DESC;
                V_ERP_SEND_YN := 'Y';

                END IF;

                V_I_GLO := 1;

                FOR INV_LIST IN
                                (
                        SELECT B.S_BP_CD, MAX(A.LINE_CD) LINE_CD,
                    SUM(E.ZERO_SUM) ZERO_GLO_SUM,
                    SUM(E.ETC) ETC_GLO, F.BP_REGNO BP_REGNO_GLO
                                                FROM S_INV_TEMP_TG_HSPF A
                        LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF B
                        ON A.COMP_ID = B.COMP_ID
                        AND A.INV_NO = B.INV_NO
                    LEFT OUTER JOIN (SELECT TOT_AMT, (FLOOR(NVL(ZERO_1,0)*XCHG_RT)+FLOOR(NVL(ZERO_2,0)*XCHG_RT)
                    +FLOOR(NVL(ZERO_3,0)*XCHG_RT)+FLOOR(NVL(ZERO_6,0)*XCHG_RT)+ZERO_4+ZERO_5+ZERO_7) ZERO_SUM,
                    ETC, INV_NO, COMP_ID
                    FROM S_EX_FNS_GLOBIS_TOT_HSPF) E
                    ON A.COMP_ID = E.COMP_ID
                    AND A.INV_NO = E.INV_NO
                    LEFT OUTER JOIN B_BIZ_HSPF F
                    ON B.COMP_ID = F.COMP_ID
                    AND F.BP_CD = '00051' /*글로비스*/
                    WHERE A.TEMP_GL_NO = V_TEMP_GL_NO
                    AND A.COMP_ID = V_COMP_ID
                    GROUP BY B.S_BP_CD,B.FORW_BP_CD,F.BP_REGNO
                                )
                                LOOP

                /* [ERP-IF] 화주(S_BP_CD) ERP 거래처 */
                SELECT NVL(MAX(ERP_BP_CD),'999999'), NVL(MAX(ERP_BP_NM),'임시고객사')
                INTO   V_ERP_BP_CD, V_ERP_BP_NM
                FROM   B_BIZ_ERP_HSPF
                WHERE  BP_CD = INV_LIST.S_BP_CD;

                /*글로비스 금액 있을때*/
                IF INV_LIST.ZERO_GLO_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', INV_LIST.ZERO_GLO_SUM, INV_LIST.ZERO_GLO_SUM, V_ITEM_GLO_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD,V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출제경비(글로비스) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.ZERO_GLO_SUM, INV_LIST.ZERO_GLO_SUM, V_ITEM_GLO_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 3, '344', 'EXP-G', '수출제경비(글로비스)', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* --------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I_GLO := V_I_GLO + 1;
                END IF;

                /*글로비스*/
                IF INV_LIST.ZERO_GLO_SUM > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'C', 0, 0, V_ITEM_GLO_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, '00051', V_TEMP_GL_NO,INV_LIST.LINE_CD, V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 1, 'V1', INV_LIST.ZERO_GLO_SUM, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 2, 'V2', TO_CHAR(V_TEMP_GL_DT,'YYYY-MM-DD'), V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 3, 'V4', 'C', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 4, 'V5', 'TX1', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 5, 'V6', '00051', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 6, 'V8', 0, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 7, 'BN2', INV_LIST.BP_REGNO_GLO, V_USR_ID);

/* ---- [ERP-IF-5] 차변 부가세대급금 (영세매입 계산서) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, '1111401', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', 0, 0, V_ITEM_GLO_DESC
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 1, '007', V_ERP_COST_CD,     V_ERP_DEPT_NM,        V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 2, '010', V_ERP_CR_BP_CD,    V_ERP_CR_BP_NM,       V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 3, '105', V_ERP_TAX_CD_ZERO, V_ERP_TAX_CD_ZERO_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 4, '030', '',                INV_LIST.ZERO_GLO_SUM,V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 5, '069', '',                0,                    V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 6, '019', '',                TO_CHAR(V_TEMP_GL_DT,'YYYYMMDD'), V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 7, '209', '',                INV_LIST.BP_REGNO_GLO,V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 8, '120', 'C',               '영세',               V_USR_ID);
/* ------------------------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I_GLO := V_I_GLO + 1;
                END IF;

                /*글로비스*/
                IF INV_LIST.ETC_GLO > 0 THEN
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, 'A', INV_LIST.ETC_GLO, INV_LIST.ETC_GLO, '수출제경비(WFG)'
                , V_INTERNAL_CD, V_TEMP_GL_DT, INV_LIST.S_BP_CD, V_TEMP_GL_NO,INV_LIST.LINE_CD,V_USR_ID);

                /*차변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 1, 'LC', '', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 3, 'BP', INV_LIST.S_BP_CD, V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 4, 'BK', '', V_USR_ID);

/* ---- [ERP-IF-5] 차변 수출제경비(WFG) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, '5420755', 'DR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', INV_LIST.ETC_GLO, INV_LIST.ETC_GLO, '수출제경비(WFG)'
                , V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 1, '007', V_ERP_COST_CD, V_ERP_DEPT_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 2, '010', V_ERP_BP_CD,   V_ERP_BP_NM,   V_USR_ID);
/*              USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 3, '344', 'EXP-W', '수출제경비(WFG)', V_USR_ID); */ /* ★TODO 거래유형 코드 확정 후 해제 */
/* ---------------------------------------- */

                /* 결의 전표 상세 등록*/
                V_I_GLO := V_I_GLO + 1;
                END IF;

                                V_LINE_CD := INV_LIST.LINE_CD;
                        END LOOP;

                IF V_GLO_TOT_AMT > 0 THEN
                /*글로비스 대변 전표 등록 */
                USP_003_A_TEMP_GL_ITEM2(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_DEPT_CD2, V_COST_CD, 'KRW', 1, '', V_GLO_TOT_AMT, V_GLO_TOT_AMT
                , V_ITEM_GLO_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, '00051', V_TEMP_GL_NO,V_LINE_CD, V_USR_ID);

                /*대변 관리항목 등록 */
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 1, 'BP', '00051', V_USR_ID);
                USP_003_A_TEMP_GL_DTL(V_COMP_ID, V_TEMP_GL_NO, V_I_GLO, 2, 'BPN', '', V_USR_ID);

/* ---- [ERP-IF-5] 대변 미지급금 (ERP 분개) ---- */
                USP_003_A_ERP_GL_ITEM(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, V_CR_ACCT_NO, 'CR', V_ORG_CHANGE_ID
                , V_ERP_DEPT_CD, V_ERP_COST_CD, 'KRW', 1, '', V_GLO_TOT_AMT, V_GLO_TOT_AMT
                , V_ITEM_GLO_DESC, V_INTERNAL_CD, V_TEMP_GL_DT, V_ERP_CR_BP_CD, V_TEMP_GL_NO, V_ERP_COST_CD, V_USR_ID);

                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 1, '007', V_ERP_COST_CD,  V_ERP_DEPT_NM,  V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 2, '010', V_ERP_CR_BP_CD, V_ERP_CR_BP_NM, V_USR_ID);
                USP_003_A_ERP_GL_DTL(V_COMP_ID, V_ERP_GL_NO, V_I_GLO, 3, '023', '',             V_TEMP_GL_NO,   V_USR_ID);
/* -------------------------------------------- */

                END IF;

                OPEN RC1 FOR
                SELECT '' FILE_NAME,'' FILE_IN_SYSTEM_NM,V_TEMP_GL_NO TEMP_GL_NO, EMP_NO
                FROM Z_USR_INFO_HSPF
                WHERE COMP_ID = V_COMP_ID
                AND USR_ID = V_USR_ID;
            END IF;

/* ================================================================================
 * [ERP-IF-4] TB_FI_UNI_SLIPH_SEND (전표 헤더) 송신
 *   - 분개(SLIPD)가 모두 만들어진 뒤 합계를 확정해서 헤더를 만든다. (CH 와 동일 순서)
 *   - 로컬 INSERT -> 금액 확정 -> @IF_LINK 복사
 * ================================================================================ */
        IF V_ERP_SEND_YN = 'Y' THEN

                SELECT NVL(SUM(DR_CALC_AMT),0)
                INTO   V_ERP_TRADE_AMT
                FROM   TB_FI_UNI_SLIPD_SEND
                WHERE  SLIP_NO = V_ERP_GL_NO
                AND    DRCR_TP = 'DR';

                V_FI_UNI_SLIPH_RECV_KEY := SEQ_TB_FI_UNI_SLIPH_SEND.NEXTVAL;

                INSERT INTO TB_FI_UNI_SLIPH_SEND (
                    FI_UNI_SLIPH_SEND_KEY,
                    CREATED_OBJECT_ID,      CREATED_PROGRAM_ID,
                    CREATION_TIMESTAMP,     CREATION_LOCAL_TIMESTAMP,
                    LAST_UPDATED_OBJECT_ID, LAST_UPDATED_PROGRAM_ID,
                    LAST_UPDATED_TIMESTAMP, LAST_UPDATED_LOCAL_TIMESTAMP,
                    COMPANY_CD,      BIZ_UNIT_CD,    SLIP_NO,
                    SLIP_FG,         SLIP_DT,        DEPT_CD,
                    EMP_NO,          CURRENCY_CD,    TRADE_EXCHANGE_RATE,
                    TRADE_AMT,       CALC_AMT,       PAY_MTH_CD,
                    PAYMENT_PLAN_DT, CUST_CD,        SLIP_ST,
                    INTERFACE_TP,    AUTO_LEDGER_TP, COST_CENTER,
                    REMARKS,         PO_SO_TP,       TRADE_TP,
                    SLIP_TP,         ERP_TRANSFER_YN,
                    EAI_STATUS,      EAI_IF_ID
                )
                SELECT
                    V_FI_UNI_SLIPH_RECV_KEY             AS FI_UNI_SLIPH_SEND_KEY,
                    'HSN'                               AS CREATED_OBJECT_ID,
                    'HSN'                               AS CREATED_PROGRAM_ID,
                    SYSTIMESTAMP                        AS CREATION_TIMESTAMP,
                    SYSTIMESTAMP                        AS CREATION_LOCAL_TIMESTAMP,
                    'HSN'                               AS LAST_UPDATED_OBJECT_ID,
                    'HSN'                               AS LAST_UPDATED_PROGRAM_ID,
                    SYSTIMESTAMP                        AS LAST_UPDATED_TIMESTAMP,
                    SYSTIMESTAMP                        AS LAST_UPDATED_LOCAL_TIMESTAMP,
                    'HSN'                               AS COMPANY_CD,
                    'S1'                                AS BIZ_UNIT_CD,
                    V_ERP_GL_NO                         AS SLIP_NO,
                    '06'                                AS SLIP_FG,          /* 부대비용 (CH 동일) */
                    TO_CHAR(V_TEMP_GL_DT, 'YYYYMMDD')   AS SLIP_DT,
                    V_ERP_DEPT_CD                       AS DEPT_CD,
                    V_ERP_EMP_NO                        AS EMP_NO,
                    'KRW'                               AS CURRENCY_CD,      /* 수출비용 전표는 전액 원화 */
                    1                                   AS TRADE_EXCHANGE_RATE,
                    V_ERP_TRADE_AMT                     AS TRADE_AMT,
                    V_ERP_TRADE_AMT                     AS CALC_AMT,
                    NULL                                AS PAY_MTH_CD,       /* 화면에 결제방법 입력 없음 */
                    NULL                                AS PAYMENT_PLAN_DT,  /* 화면에 결제예정일 입력 없음 */
                    NVL(V_ERP_CR_BP_CD, '999999')       AS CUST_CD,
                    '0'                                 AS SLIP_ST,
                    'EX'                                AS INTERFACE_TP,     /* 부대비용:EX 매입:PO 매출:SO */
                    '105'                               AS AUTO_LEDGER_TP,   /* 부대비용 (CH 동일) */
                    V_ERP_COST_CD                       AS COST_CENTER,
                    V_ERP_REMARKS                       AS REMARKS,
                    '1'                                 AS PO_SO_TP,
                    '1'                                 AS TRADE_TP,
                    '03'                                AS SLIP_TP,
                    'N'                                 AS ERP_TRANSFER_YN,
                    'ST'                                AS EAI_STATUS,
                    'HSNETW-ERPFI-001'                  AS EAI_IF_ID
                FROM DUAL;

                INSERT INTO TB_FI_UNI_SLIPH_SEND@IF_LINK (
                    FI_UNI_SLIPH_SEND_KEY,
                    CREATED_OBJECT_ID,      CREATED_PROGRAM_ID,
                    CREATION_TIMESTAMP,     CREATION_LOCAL_TIMESTAMP,
                    LAST_UPDATED_OBJECT_ID, LAST_UPDATED_PROGRAM_ID,
                    LAST_UPDATED_TIMESTAMP, LAST_UPDATED_LOCAL_TIMESTAMP,
                    COMPANY_CD,      BIZ_UNIT_CD,    SLIP_NO,
                    SLIP_FG,         SLIP_DT,        DEPT_CD,
                    EMP_NO,          CURRENCY_CD,    TRADE_EXCHANGE_RATE,
                    TRADE_AMT,       CALC_AMT,       PAY_MTH_CD,
                    PAYMENT_PLAN_DT, CUST_CD,        SLIP_ST,
                    INTERFACE_TP,    AUTO_LEDGER_TP, COST_CENTER,
                    REMARKS,         PO_SO_TP,       TRADE_TP,
                    SLIP_TP,         ERP_TRANSFER_YN,
                    EAI_STATUS,      EAI_IF_ID
                )
                SELECT
                    FI_UNI_SLIPH_SEND_KEY,
                    CREATED_OBJECT_ID,      CREATED_PROGRAM_ID,
                    CREATION_TIMESTAMP,     CREATION_LOCAL_TIMESTAMP,
                    LAST_UPDATED_OBJECT_ID, LAST_UPDATED_PROGRAM_ID,
                    LAST_UPDATED_TIMESTAMP, LAST_UPDATED_LOCAL_TIMESTAMP,
                    COMPANY_CD,      BIZ_UNIT_CD,    SLIP_NO,
                    SLIP_FG,         SLIP_DT,        DEPT_CD,
                    EMP_NO,          CURRENCY_CD,    TRADE_EXCHANGE_RATE,
                    TRADE_AMT,       CALC_AMT,       PAY_MTH_CD,
                    PAYMENT_PLAN_DT, CUST_CD,        SLIP_ST,
                    INTERFACE_TP,    AUTO_LEDGER_TP, COST_CENTER,
                    REMARKS,         PO_SO_TP,       TRADE_TP,
                    SLIP_TP,         ERP_TRANSFER_YN,
                    EAI_STATUS,      EAI_IF_ID
                FROM TB_FI_UNI_SLIPH_SEND
                WHERE FI_UNI_SLIPH_SEND_KEY = V_FI_UNI_SLIPH_RECV_KEY;

/* ======== [ERP-IF-6] 매핑테이블에 ERP 전표번호 보관 (취소/추적용) ======== */
                UPDATE S_INV_TEMP_TG_HSPF
                SET    ERP_GL_NO = V_ERP_GL_NO
                WHERE  COMP_ID    = V_COMP_ID
                AND    TEMP_GL_NO = V_TEMP_GL_NO;

        ELSE
                /* 헤더(A_TEMP_GL)가 만들어지지 않은 경우(예: 글로비스 합계 0).
                 * USP_003_A_ERP_GL_ITEM/DTL 이 먼저 만들어 둔 분개가 있으면 헤더 없는 고아행이
                 * 되므로 로컬/@IF_LINK 양쪽에서 회수한다. */
                DELETE FROM TB_FI_UNI_SLIP_MGMT_SEND@IF_LINK WHERE SLIP_NO = V_ERP_GL_NO;
                DELETE FROM TB_FI_UNI_SLIPD_SEND@IF_LINK     WHERE SLIP_NO = V_ERP_GL_NO;
                DELETE FROM TB_FI_UNI_SLIP_MGMT_SEND         WHERE SLIP_NO = V_ERP_GL_NO;
                DELETE FROM TB_FI_UNI_SLIPD_SEND             WHERE SLIP_NO = V_ERP_GL_NO;
        END IF;
/* ================================================================================ */

        END IF;

        IF V_TYPE = 'D' THEN

        V_CNT := 0;

        SELECT COUNT(*)
                INTO   V_CNT
                FROM   L_APPR_H@HSN_ELEC A
                       LEFT OUTER JOIN L_APPR_D@HSN_ELEC B
                       ON     A.APP_MGM_NO = B.APP_MGM_NO
                WHERE  GL_NO               = V_TEMP_GL_NO
                AND    APPROV_CHK          = 'Y';

                OPEN RC1 FOR
                SELECT FILE_NAME,FILE_IN_SYSTEM_NM, CASE WHEN V_CNT > 0 THEN 'NO' ELSE V_TEMP_GL_NO END TEMP_GL_NO, C.EMP_NO
                FROM S_INV_TEMP_TG_HSPF A
                LEFT OUTER JOIN S_BL_DOC_FILE_TOT_HSPF B
                ON A.INV_NO = B.INV_NO
                AND A.COMP_ID = B.COMP_ID
                AND B.DOC_TYPE = 'INS'
                LEFT OUTER JOIN Z_USR_INFO_HSPF C
                ON C.COMP_ID = V_COMP_ID
                AND C.USR_ID = V_USR_ID
                WHERE A.COMP_ID = V_COMP_ID
                AND A.TEMP_GL_NO = V_TEMP_GL_NO;

                IF V_CNT = 0 THEN

/* ======== [ERP-IF] 미송신 상태의 ERP 송신 대기건 회수 ========
 *  CH / EB 는 취소시 송신테이블을 손대지 않는다(운영 합의 후 반영 대상).
 *  아직 EAI 가 가져가지 않은 건(ERP_TRANSFER_YN='N' AND EAI_STATUS='ST')만
 *  회수하려면 아래 블록의 주석을 해제할 것. ★재무팀/EAI 담당 확인 후 적용.
 *
                        SELECT MAX(ERP_GL_NO)
                        INTO   V_ERP_GL_NO
                        FROM   S_INV_TEMP_TG_HSPF
                        WHERE  COMP_ID    = V_COMP_ID
                        AND    TEMP_GL_NO = V_TEMP_GL_NO;

                        IF V_ERP_GL_NO IS NOT NULL THEN
                                DELETE FROM TB_FI_UNI_SLIP_MGMT_SEND@IF_LINK WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST';
                                DELETE FROM TB_FI_UNI_SLIPD_SEND@IF_LINK     WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST';
                                DELETE FROM TB_FI_UNI_SLIPH_SEND@IF_LINK     WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST' AND ERP_TRANSFER_YN = 'N';

                                DELETE FROM TB_FI_UNI_SLIP_MGMT_SEND WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST';
                                DELETE FROM TB_FI_UNI_SLIPD_SEND     WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST';
                                DELETE FROM TB_FI_UNI_SLIPH_SEND     WHERE SLIP_NO = V_ERP_GL_NO AND EAI_STATUS = 'ST' AND ERP_TRANSFER_YN = 'N';
                        END IF;
 * ============================================================ */

                    DELETE FROM S_INV_TEMP_TG_HSPF WHERE COMP_ID = V_COMP_ID AND TEMP_GL_NO = V_TEMP_GL_NO;
                                DELETE from A_TEMP_GL WHERE TEMP_GL_NO=V_TEMP_GL_NO AND COMP_ID = V_COMP_ID;
                                                                        DELETE FROM A_TEMP_GL_ITEM WHERE TEMP_GL_NO=V_TEMP_GL_NO AND COMP_ID = V_COMP_ID;
                                                                        DELETE FROM A_TEMP_GL_DTL WHERE TEMP_GL_NO=V_TEMP_GL_NO AND COMP_ID = V_COMP_ID;
                END IF;
        END IF;
END;
