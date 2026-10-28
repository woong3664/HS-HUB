--------------------------------------------------------------------------------
-- 화승HUB 신규제품 프로세스 : 프로시저 (Tibero)
--
--   선행 : 04_HUB_NEWPROD_DDL.sql
--          06_HUB_NEWPROD_FILE.sql  (목록 커서가 첨부 테이블을 읽는다. 06 을 먼저 실행한다)
--          02_HUB_SOURCING_PROC.sql (UFN_HUB_DOC_NO_HSPF / USP_HUB_HIST_INS_HSPF)
--
--   트랜잭션 규약 / 낙관적 락 / 에러 코드는 02_HUB_SOURCING_PROC.sql 머리말과 같다.
--     -20001 필수값 누락        -20002 존재하지 않는 문서
--     -20003 허용되지 않은 상태 전이                -20004 권한 없음
--     -20009 다른 사용자가 먼저 수정 (낙관적 락 충돌)
--
--   [롤 판정]
--     AD        구매팀(관리자)  : 접수 / 미접수
--     HUB_TECH  기술팀          : 승인 / 미승인
--     그 외     공급사          : 작성 / 제출 (세션 BP_CD 기준 자사 건만)
--     롤을 못 읽은(NULL) 사용자는 가장 제한적인 공급사로 본다. NVL 로 감싸는 이유는
--     USP_HUB_PROD_PROP_HSPF 주석 참고.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 신규 제품 제안 (공급사) / 신규 제품 제안 현황 (전체)
--
--   V_TYPE : S       목록 (신규 제품 제안 화면)
--                      공급사 : 자사 건 전체(작성중 포함)
--                      사내   : 작성중 제외 전체
--            S_STAT  목록 (현황 화면). S 와 같고 작성중은 누구에게도 보이지 않는다.
--            S_HIST  특정 건의 처리 이력 (공급사는 자사 건만)
--            I       신규작성(작성중)
--            U       수정            TMP|RET
--            D       삭제(논리)      TMP|RET
--            SUBMIT  제출            TMP|RET -> SUB
--            CANCEL  제출취소        SUB     -> TMP  (구매팀 접수 전까지)
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_NP_PROP_HSPF
(
    V_COMP_ID    IN  VARCHAR,
    V_TYPE       IN  VARCHAR,
    V_USR_ID     IN  VARCHAR,
    V_ROLE_CD    IN  VARCHAR,
    V_MY_BP_CD   IN  VARCHAR,
    -- 키 / 조회조건
    V_NP_NO      IN  VARCHAR,
    V_STAT_CD    IN  VARCHAR,
    V_CAT_CD     IN  VARCHAR,   -- 조회조건이자 등록값. 조회 시 'T' 는 전체.
    V_KEYWORD    IN  VARCHAR,
    V_DT_FR      IN  VARCHAR,
    V_DT_TO      IN  VARCHAR,
    -- 등록/수정 값
    V_PROD_NM    IN  VARCHAR,
    V_MAKER      IN  VARCHAR,
    V_ORIGIN     IN  VARCHAR,
    V_MODEL_NO   IN  VARCHAR,
    V_UNIT_PRC   IN  VARCHAR,
    V_CURR_CD    IN  VARCHAR,
    V_MOQ        IN  VARCHAR,
    V_UOM        IN  VARCHAR,
    V_LEAD_TIME  IN  VARCHAR,
    V_PROD_DESC  IN  VARCHAR,
    V_APPLY_DESC IN  VARCHAR,
    V_REMARK     IN  VARCHAR,
    V_VER_TOKEN  IN  VARCHAR,
    V_OUT_NO     OUT VARCHAR,
    V_CURSOR     OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_BP        VARCHAR(20);
    L_VER       VARCHAR(30);
    L_NEW_NO    VARCHAR(20);
    L_CNT       NUMBER;
    L_SUPP_YN   VARCHAR(1);
BEGIN
    V_OUT_NO := NULL;

    -- BOOLEAN 이 아니라 VARCHAR 플래그 : 아래 커서 WHERE 절에서 직접 참조한다.
    IF NVL(V_ROLE_CD, 'X') IN ('AD', 'HUB_TECH') THEN
        L_SUPP_YN := 'N';
    ELSE
        L_SUPP_YN := 'Y';
    END IF;

    ----------------------------------------------------------------------------
    IF V_TYPE IN ('S', 'S_STAT') THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT P.COMP_ID,
                   P.NP_NO,
                   P.BP_CD,
                   BP.BP_NM,
                   P.PROD_NM,
                   P.CAT_CD,
                   C1.DTL_NM                                   AS CAT_NM,
                   P.MAKER,
                   P.ORIGIN,
                   P.MODEL_NO,
                   P.UNIT_PRC,
                   P.CURR_CD,
                   P.MOQ,
                   P.UOM,
                   P.LEAD_TIME,
                   P.PROD_DESC,
                   P.APPLY_DESC,
                   P.REMARK,
                   P.STAT_CD,
                   C2.DTL_NM                                   AS STAT_NM,
                   C2.ATTR1                                    AS STAT_CLS,
                   P.REQ_USR_ID,
                   U0.USR_NM                                   AS REQ_USR_NM,
                   TO_CHAR(P.SUB_DT,  'YYYY-MM-DD HH24:MI')    AS SUB_DT,
                   P.RCV_USR_ID,
                   U1.USR_NM                                   AS RCV_USR_NM,
                   TO_CHAR(P.RCV_DT,  'YYYY-MM-DD HH24:MI')    AS RCV_DT,
                   P.RCV_COMMENT,
                   P.TECH_USR_ID,
                   U2.USR_NM                                   AS TECH_USR_NM,
                   TO_CHAR(P.TECH_DT, 'YYYY-MM-DD HH24:MI')    AS TECH_DT,
                   P.TECH_COMMENT,
                   TO_CHAR(P.INSRT_DT,'YYYY-MM-DD')            AS INSRT_DT,
                   TO_CHAR(P.UPDT_DT, 'YYYYMMDDHH24MISSFF6')   AS VER_TOKEN,
                   -- 첨부 보유 여부. 목록의 '첨부서류' 칸(☑ MSDS / ☐ TDS ...) 표시용
                   (SELECT COUNT(*) FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO) AS FILE_CNT,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'MSDS') AS MSDS_YN,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'TDS')  AS TDS_YN,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'COA')  AS COA_YN,
                   -- 단계별 판단 결과. 현황 화면에서 '구매팀 접수' / '기술팀 승인' 컬럼으로 쓴다.
                   CASE WHEN P.STAT_CD IN ('RCV', 'APR', 'REJ') THEN '접수'
                        WHEN P.STAT_CD = 'RET'                  THEN '미접수'
                        WHEN P.STAT_CD = 'SUB'                  THEN '대기'
                        ELSE '' END                            AS RCV_RESULT,
                   CASE WHEN P.STAT_CD = 'APR'                  THEN '승인'
                        WHEN P.STAT_CD = 'REJ'                  THEN '미승인'
                        WHEN P.STAT_CD = 'RCV'                  THEN '검토중'
                        ELSE '' END                            AS TECH_RESULT,
                   -- 화면 버튼 활성 판단용. 자사 건 + 편집 가능 상태일 때만 Y
                   CASE WHEN L_SUPP_YN = 'Y'
                              AND P.BP_CD = V_MY_BP_CD
                              AND P.STAT_CD IN ('TMP', 'RET')
                        THEN 'Y' ELSE 'N' END                  AS EDITABLE_YN
              FROM HUB_NP_PROP_HSPF P
                   LEFT OUTER JOIN B_BIZ_HSPF BP
                     ON BP.COMP_ID = P.COMP_ID AND BP.BP_CD = P.BP_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C1
                     ON C1.COMP_ID = P.COMP_ID AND C1.MAST_CD = 'SRC_CAT' AND C1.DTL_CD = P.CAT_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C2
                     ON C2.COMP_ID = P.COMP_ID AND C2.MAST_CD = 'NP_STAT' AND C2.DTL_CD = P.STAT_CD
                   -- UPPER 로 맞춘다. 사유는 USP_HUB_SRC_REQ_HSPF 의 같은 조인 주석 참고.
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U0
                     ON U0.COMP_ID = P.COMP_ID AND UPPER(U0.USR_ID) = P.REQ_USR_ID
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U1
                     ON U1.COMP_ID = P.COMP_ID AND UPPER(U1.USR_ID) = P.RCV_USR_ID
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U2
                     ON U2.COMP_ID = P.COMP_ID AND UPPER(U2.USR_ID) = P.TECH_USR_ID
             WHERE P.COMP_ID = V_COMP_ID
               AND P.USE_YN  = 'Y'
               -- 공급사는 자사 건만. 화면 파라미터가 아니라 세션 BP_CD 로 강제한다.
               AND (L_SUPP_YN = 'N' OR P.BP_CD = V_MY_BP_CD)
               -- 작성중은 작성한 공급사의 '신규 제품 제안' 화면에서만 보인다.
               AND (P.STAT_CD <> 'TMP' OR (V_TYPE = 'S' AND L_SUPP_YN = 'Y'))
               AND (V_STAT_CD IS NULL OR V_STAT_CD IN ('', 'T') OR P.STAT_CD = V_STAT_CD)
               AND (V_CAT_CD  IS NULL OR V_CAT_CD  IN ('', 'T') OR P.CAT_CD  = V_CAT_CD)
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(P.NP_NO)    LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.PROD_NM)  LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.MAKER)    LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(BP.BP_NM)   LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND (V_DT_FR   IS NULL OR V_DT_FR = ''
                    OR P.INSRT_DT >= TO_TIMESTAMP(V_DT_FR || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'))
               AND (V_DT_TO   IS NULL OR V_DT_TO = ''
                    OR P.INSRT_DT <  TO_TIMESTAMP(V_DT_TO || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS') + 1)
             ORDER BY P.INSRT_DT DESC, P.NP_NO DESC;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_HIST' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT H.SEQ,
                   H.ACT_CD,
                   CASE H.ACT_CD
                        WHEN 'I'       THEN '작성'
                        WHEN 'U'       THEN '수정'
                        WHEN 'D'       THEN '삭제'
                        WHEN 'SUBMIT'  THEN '제출'
                        WHEN 'CANCEL'  THEN '제출취소'
                        WHEN 'RECEIVE' THEN '구매팀 접수'
                        WHEN 'RETURN'  THEN '구매팀 미접수'
                        WHEN 'APPROVE' THEN '기술팀 승인'
                        WHEN 'REJECT'  THEN '기술팀 미승인'
                        ELSE H.ACT_CD END                      AS ACT_NM,
                   CF.DTL_NM                                   AS FR_STAT_NM,
                   CT.DTL_NM                                   AS TO_STAT_NM,
                   CT.ATTR1                                    AS TO_STAT_CLS,
                   U.USR_NM                                    AS ACT_USR_NM,
                   TO_CHAR(H.ACT_DT, 'YYYY-MM-DD HH24:MI')     AS ACT_DT,
                   H.ACT_COMMENT
              FROM HUB_DOC_HIST_HSPF H
                   LEFT OUTER JOIN HUB_CODE_HSPF CF
                     ON CF.COMP_ID = H.COMP_ID AND CF.MAST_CD = 'NP_STAT' AND CF.DTL_CD = H.FR_STAT_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF CT
                     ON CT.COMP_ID = H.COMP_ID AND CT.MAST_CD = 'NP_STAT' AND CT.DTL_CD = H.TO_STAT_CD
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U
                     ON U.COMP_ID = H.COMP_ID AND UPPER(U.USR_ID) = H.ACT_USR_ID
             WHERE H.COMP_ID  = V_COMP_ID
               AND H.DOC_TYPE = 'NP'
               AND H.DOC_NO   = V_NP_NO
               -- 공급사는 자사 건 이력만. 문서번호만 바꿔 타사 이력을 읽지 못하게 한다.
               AND EXISTS (SELECT 1 FROM HUB_NP_PROP_HSPF P
                            WHERE P.COMP_ID = H.COMP_ID
                              AND P.NP_NO   = H.DOC_NO
                              AND (L_SUPP_YN = 'N' OR P.BP_CD = V_MY_BP_CD))
             ORDER BY H.SEQ;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'I' THEN
    ----------------------------------------------------------------------------
        IF L_SUPP_YN = 'N' THEN
            RAISE_APPLICATION_ERROR(-20004, '신규 제품 제안은 공급사만 작성할 수 있습니다.');
        END IF;
        IF V_MY_BP_CD IS NULL OR TRIM(V_MY_BP_CD) = '' THEN
            RAISE_APPLICATION_ERROR(-20004, '공급사 정보가 없는 사용자는 제안을 작성할 수 없습니다.');
        END IF;
        IF V_PROD_NM IS NULL OR TRIM(V_PROD_NM) = '' THEN
            RAISE_APPLICATION_ERROR(-20001, '제품명은 필수입니다.');
        END IF;

        L_NEW_NO := UFN_HUB_DOC_NO_HSPF(V_COMP_ID, 'NP', V_USR_ID);

        INSERT INTO HUB_NP_PROP_HSPF
            (COMP_ID, NP_NO, BP_CD, PROD_NM, CAT_CD, MAKER, ORIGIN, MODEL_NO,
             UNIT_PRC, CURR_CD, MOQ, UOM, LEAD_TIME, PROD_DESC, APPLY_DESC, REMARK,
             STAT_CD, REQ_USR_ID, USE_YN,
             INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
        VALUES
            (V_COMP_ID, L_NEW_NO, V_MY_BP_CD, TRIM(V_PROD_NM), NULLIF(V_CAT_CD, ''),
             NULLIF(V_MAKER, ''), NULLIF(V_ORIGIN, ''), NULLIF(V_MODEL_NO, ''),
             TO_NUMBER(NULLIF(V_UNIT_PRC, '')), NULLIF(V_CURR_CD, ''),
             TO_NUMBER(NULLIF(V_MOQ, '')), NULLIF(V_UOM, ''),
             TO_NUMBER(NULLIF(V_LEAD_TIME, '')),
             NULLIF(V_PROD_DESC, ''), NULLIF(V_APPLY_DESC, ''), NULLIF(V_REMARK, ''),
             'TMP', UPPER(V_USR_ID), 'Y',
             UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

        USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', L_NEW_NO, 'I', NULL, 'TMP', UPPER(V_USR_ID), NULL);

        V_OUT_NO := L_NEW_NO;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE IN ('U', 'D', 'SUBMIT', 'CANCEL') THEN
    ----------------------------------------------------------------------------
        BEGIN
            SELECT STAT_CD, BP_CD, TO_CHAR(UPDT_DT, 'YYYYMMDDHH24MISSFF6')
              INTO L_STAT, L_BP, L_VER
              FROM HUB_NP_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '신규 제품 제안 ' || V_NP_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        -- 작성 계열은 작성한 공급사만. 사내 사용자는 승인 관리에서 판단만 한다.
        -- 양쪽 NULL 을 서로 다른 기본값으로 감싸 불일치로 판정한다(USP_HUB_PROD_PROP_HSPF 참고).
        IF L_SUPP_YN = 'N' THEN
            RAISE_APPLICATION_ERROR(-20004, '신규 제품 제안은 공급사만 수정할 수 있습니다.');
        END IF;
        IF NVL(L_BP, '~NONE~') <> NVL(V_MY_BP_CD, '~MINE~') THEN
            RAISE_APPLICATION_ERROR(-20004, '자사 제안만 처리할 수 있습니다.');
        END IF;

        IF V_VER_TOKEN IS NOT NULL AND V_VER_TOKEN <> '' AND V_VER_TOKEN <> L_VER THEN
            RAISE_APPLICATION_ERROR(-20009, '다른 사용자가 먼저 수정했습니다. 다시 조회한 뒤 시도하세요.');
        END IF;

        IF V_TYPE = 'U' THEN
            IF L_STAT NOT IN ('TMP', 'RET') THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 또는 미접수 상태만 수정할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_PROD_NM IS NULL OR TRIM(V_PROD_NM) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '제품명은 필수입니다.');
            END IF;

            UPDATE HUB_NP_PROP_HSPF
               SET PROD_NM     = TRIM(V_PROD_NM),
                   CAT_CD      = NULLIF(V_CAT_CD, ''),
                   MAKER       = NULLIF(V_MAKER, ''),
                   ORIGIN      = NULLIF(V_ORIGIN, ''),
                   MODEL_NO    = NULLIF(V_MODEL_NO, ''),
                   UNIT_PRC    = TO_NUMBER(NULLIF(V_UNIT_PRC, '')),
                   CURR_CD     = NULLIF(V_CURR_CD, ''),
                   MOQ         = TO_NUMBER(NULLIF(V_MOQ, '')),
                   UOM         = NULLIF(V_UOM, ''),
                   LEAD_TIME   = TO_NUMBER(NULLIF(V_LEAD_TIME, '')),
                   PROD_DESC   = NULLIF(V_PROD_DESC, ''),
                   APPLY_DESC  = NULLIF(V_APPLY_DESC, ''),
                   REMARK      = NULLIF(V_REMARK, ''),
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, 'U', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'D' THEN
            IF L_STAT NOT IN ('TMP', 'RET') THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 또는 미접수 상태만 삭제할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_NP_PROP_HSPF
               SET USE_YN      = 'N',
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, 'D', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'SUBMIT' THEN
            IF L_STAT NOT IN ('TMP', 'RET') THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 또는 미접수 상태만 제출할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            -- 재제출이면 이전 미접수 판단을 지운다. 이전 의견은 이력에 남아 있다.
            UPDATE HUB_NP_PROP_HSPF
               SET STAT_CD     = 'SUB',
                   SUB_DT      = SYSTIMESTAMP,
                   RCV_USR_ID  = NULL,
                   RCV_DT      = NULL,
                   RCV_COMMENT = NULL,
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, 'SUBMIT', L_STAT, 'SUB', UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'CANCEL' THEN
            IF L_STAT <> 'SUB' THEN
                RAISE_APPLICATION_ERROR(-20003, '접수대기 상태만 제출을 취소할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_NP_PROP_HSPF
               SET STAT_CD     = 'TMP',
                   SUB_DT      = NULL,
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, 'CANCEL', L_STAT, 'TMP', UPPER(V_USR_ID), NULL);
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 2. 신규제품 승인 관리 (구매팀 접수 / 기술팀 승인)
--
--   V_TYPE : S        목록
--                       AD       : 작성중 제외 전체. 접수대기(SUB) 가 미결
--                       HUB_TECH : 구매팀이 접수한 건(RCV/APR/REJ). 기술검토(RCV) 가 미결
--                       공급사   : 거절
--            RECEIVE  접수       SUB -> RCV   (AD)
--            RETURN   미접수     SUB -> RET   (AD, 의견 필수)
--            APPROVE  승인       RCV -> APR   (HUB_TECH)
--            REJECT   미승인     RCV -> REJ   (HUB_TECH, 의견 필수)
--
--   [단계별 권한을 나눈 이유]
--     구매팀은 '받을지'를, 기술팀은 '쓸 수 있는지'를 판단한다.
--     관리자(AD)라도 기술 승인은 하지 않는다. 기술 판단 없이 승인된 건이 생기면
--     현황 화면의 '기술팀 승인' 이 의미를 잃는다.
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_NP_APPR_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    V_NP_NO     IN  VARCHAR,
    V_STAT_CD   IN  VARCHAR,
    V_KEYWORD   IN  VARCHAR,
    V_DT_FR     IN  VARCHAR,
    V_DT_TO     IN  VARCHAR,
    V_COMMENT   IN  VARCHAR,
    V_VER_TOKEN IN  VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_VER       VARCHAR(30);
    L_ROLE      VARCHAR(20);
    L_PEND      VARCHAR(20);
BEGIN
    L_ROLE := NVL(V_ROLE_CD, 'X');

    IF L_ROLE NOT IN ('AD', 'HUB_TECH') THEN
        RAISE_APPLICATION_ERROR(-20004, '승인 관리 권한이 없습니다.');
    END IF;

    -- 롤별 미결 상태. 목록 정렬과 대기일 계산에 쓴다.
    IF L_ROLE = 'AD' THEN
        L_PEND := 'SUB';
    ELSE
        L_PEND := 'RCV';
    END IF;

    ----------------------------------------------------------------------------
    IF V_TYPE = 'S' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT P.COMP_ID,
                   P.NP_NO,
                   P.BP_CD,
                   BP.BP_NM,
                   P.PROD_NM,
                   P.CAT_CD,
                   C1.DTL_NM                                   AS CAT_NM,
                   P.MAKER,
                   P.ORIGIN,
                   P.MODEL_NO,
                   P.UNIT_PRC,
                   P.CURR_CD,
                   P.MOQ,
                   P.UOM,
                   P.LEAD_TIME,
                   P.PROD_DESC,
                   P.APPLY_DESC,
                   P.REMARK,
                   P.STAT_CD,
                   C2.DTL_NM                                   AS STAT_NM,
                   C2.ATTR1                                    AS STAT_CLS,
                   U0.USR_NM                                   AS REQ_USR_NM,
                   TO_CHAR(P.SUB_DT,  'YYYY-MM-DD HH24:MI')    AS SUB_DT,
                   U1.USR_NM                                   AS RCV_USR_NM,
                   TO_CHAR(P.RCV_DT,  'YYYY-MM-DD HH24:MI')    AS RCV_DT,
                   P.RCV_COMMENT,
                   U2.USR_NM                                   AS TECH_USR_NM,
                   TO_CHAR(P.TECH_DT, 'YYYY-MM-DD HH24:MI')    AS TECH_DT,
                   P.TECH_COMMENT,
                   TO_CHAR(P.UPDT_DT, 'YYYYMMDDHH24MISSFF6')   AS VER_TOKEN,
                   -- 첨부 보유 여부. 판단 전에 서류가 갖춰졌는지 목록에서 바로 본다.
                   (SELECT COUNT(*) FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO) AS FILE_CNT,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'MSDS') AS MSDS_YN,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'TDS')  AS TDS_YN,
                   (SELECT MAX('Y') FROM HUB_NP_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.NP_NO = P.NP_NO AND F.TYPE_CD = 'COA')  AS COA_YN,
                   -- 내 차례로 넘어온 뒤 경과일. 구매팀은 제출일, 기술팀은 접수일 기준.
                   CASE WHEN P.STAT_CD = 'SUB'
                        THEN TRUNC(SYSDATE) - TRUNC(CAST(P.SUB_DT AS DATE))
                        WHEN P.STAT_CD = 'RCV'
                        THEN TRUNC(SYSDATE) - TRUNC(CAST(P.RCV_DT AS DATE))
                   END                                         AS WAIT_DAYS,
                   CASE WHEN P.STAT_CD = L_PEND THEN 'Y' ELSE 'N' END AS MY_TURN_YN
              FROM HUB_NP_PROP_HSPF P
                   LEFT OUTER JOIN B_BIZ_HSPF BP
                     ON BP.COMP_ID = P.COMP_ID AND BP.BP_CD = P.BP_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C1
                     ON C1.COMP_ID = P.COMP_ID AND C1.MAST_CD = 'SRC_CAT' AND C1.DTL_CD = P.CAT_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C2
                     ON C2.COMP_ID = P.COMP_ID AND C2.MAST_CD = 'NP_STAT' AND C2.DTL_CD = P.STAT_CD
                   -- UPPER 로 맞춘다. 사유는 USP_HUB_SRC_REQ_HSPF 의 같은 조인 주석 참고.
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U0
                     ON U0.COMP_ID = P.COMP_ID AND UPPER(U0.USR_ID) = P.REQ_USR_ID
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U1
                     ON U1.COMP_ID = P.COMP_ID AND UPPER(U1.USR_ID) = P.RCV_USR_ID
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U2
                     ON U2.COMP_ID = P.COMP_ID AND UPPER(U2.USR_ID) = P.TECH_USR_ID
             WHERE P.COMP_ID = V_COMP_ID
               AND P.USE_YN  = 'Y'
               AND P.STAT_CD <> 'TMP'
               -- 기술팀은 구매팀이 접수한 건부터 본다.
               AND (L_ROLE = 'AD' OR P.STAT_CD IN ('RCV', 'APR', 'REJ'))
               AND (V_STAT_CD IS NULL OR V_STAT_CD IN ('', 'T') OR P.STAT_CD = V_STAT_CD)
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(P.NP_NO)   LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.PROD_NM) LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.MAKER)   LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(BP.BP_NM)  LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND (V_DT_FR   IS NULL OR V_DT_FR = ''
                    OR P.SUB_DT >= TO_TIMESTAMP(V_DT_FR || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'))
               AND (V_DT_TO   IS NULL OR V_DT_TO = ''
                    OR P.SUB_DT <  TO_TIMESTAMP(V_DT_TO || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS') + 1)
             -- 내 차례인 건 먼저, 그 안에서는 오래 기다린 건 먼저.
             ORDER BY CASE WHEN P.STAT_CD = L_PEND THEN 0 ELSE 1 END,
                      P.SUB_DT;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE IN ('RECEIVE', 'RETURN', 'APPROVE', 'REJECT') THEN
    ----------------------------------------------------------------------------
        IF V_TYPE IN ('RECEIVE', 'RETURN') AND L_ROLE <> 'AD' THEN
            RAISE_APPLICATION_ERROR(-20004, '접수 판단은 구매팀만 할 수 있습니다.');
        END IF;
        IF V_TYPE IN ('APPROVE', 'REJECT') AND L_ROLE <> 'HUB_TECH' THEN
            RAISE_APPLICATION_ERROR(-20004, '승인 판단은 기술팀만 할 수 있습니다.');
        END IF;

        BEGIN
            SELECT STAT_CD, TO_CHAR(UPDT_DT, 'YYYYMMDDHH24MISSFF6')
              INTO L_STAT, L_VER
              FROM HUB_NP_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '신규 제품 제안 ' || V_NP_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        IF V_VER_TOKEN IS NOT NULL AND V_VER_TOKEN <> '' AND V_VER_TOKEN <> L_VER THEN
            RAISE_APPLICATION_ERROR(-20009, '다른 사용자가 먼저 처리했습니다. 다시 조회한 뒤 시도하세요.');
        END IF;

        IF V_TYPE IN ('RETURN', 'REJECT') AND (V_COMMENT IS NULL OR TRIM(V_COMMENT) = '') THEN
            RAISE_APPLICATION_ERROR(-20001, '사유는 필수입니다. 공급사에 그대로 전달됩니다.');
        END IF;

        IF V_TYPE IN ('RECEIVE', 'RETURN') THEN
            IF L_STAT <> 'SUB' THEN
                RAISE_APPLICATION_ERROR(-20003, '접수대기 상태만 접수 판단할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_NP_PROP_HSPF
               SET STAT_CD     = CASE V_TYPE WHEN 'RECEIVE' THEN 'RCV' ELSE 'RET' END,
                   RCV_USR_ID  = UPPER(V_USR_ID),
                   RCV_DT      = SYSTIMESTAMP,
                   RCV_COMMENT = NULLIF(TRIM(V_COMMENT), ''),
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, V_TYPE, L_STAT,
                                  CASE V_TYPE WHEN 'RECEIVE' THEN 'RCV' ELSE 'RET' END,
                                  UPPER(V_USR_ID), NULLIF(TRIM(V_COMMENT), ''));

        ELSE
            IF L_STAT <> 'RCV' THEN
                RAISE_APPLICATION_ERROR(-20003, '기술검토 상태만 승인 판단할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_NP_PROP_HSPF
               SET STAT_CD      = CASE V_TYPE WHEN 'APPROVE' THEN 'APR' ELSE 'REJ' END,
                   TECH_USR_ID  = UPPER(V_USR_ID),
                   TECH_DT      = SYSTIMESTAMP,
                   TECH_COMMENT = NULLIF(TRIM(V_COMMENT), ''),
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'NP', V_NP_NO, V_TYPE, L_STAT,
                                  CASE V_TYPE WHEN 'APPROVE' THEN 'APR' ELSE 'REJ' END,
                                  UPPER(V_USR_ID), NULLIF(TRIM(V_COMMENT), ''));
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 3. 컴파일 오류 확인
--------------------------------------------------------------------------------
-- SELECT NAME, TYPE, LINE, POSITION, TEXT FROM ALL_ERRORS
--  WHERE OWNER = USER
--    AND NAME IN ('USP_HUB_NP_PROP_HSPF', 'USP_HUB_NP_APPR_HSPF')
--  ORDER BY NAME, LINE;


--------------------------------------------------------------------------------
-- 4. 롤백
--------------------------------------------------------------------------------
-- DROP PROCEDURE USP_HUB_NP_APPR_HSPF;
-- DROP PROCEDURE USP_HUB_NP_PROP_HSPF;
