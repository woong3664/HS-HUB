--------------------------------------------------------------------------------
-- 화승HUB 소싱 프로세스 : 프로시저 (Tibero)
--
--   선행 : 01_HUB_SOURCING_DDL.sql
--
--   [트랜잭션 규약]
--     프로시저는 COMMIT / ROLLBACK 을 하지 않는다.
--     호출측 JSP 가 setAutoCommit(false) 로 열고, 배치 전체를 한 번에 commit 한다.
--     검증 실패는 RAISE_APPLICATION_ERROR 로 올려 JSP 가 rollback 하게 한다.
--     -> 기존 TOT 패턴은 SYNC 루프 중간에 실패하면 앞 행만 반영되는 문제가 있었다.
--
--   [낙관적 락]
--     조회 시 TO_CHAR(UPDT_DT,'YYYYMMDDHH24MISSFF6') 를 VER_TOKEN 으로 내려주고,
--     수정 시 되돌려 받아 현재 값과 비교한다. 불일치면 -20009 로 거절한다.
--     별도 버전 컬럼 없이 동시 수정 유실을 막는다.
--
--   [상태 전이]
--     화면이 보내는 상태값을 신뢰하지 않는다. 프로시저가 현재 상태를 읽어
--     허용된 전이인지 검증한 뒤에만 변경한다.
--
--   [에러 코드]
--     -20001 필수값 누락        -20002 존재하지 않는 문서
--     -20003 허용되지 않은 상태 전이                -20004 권한 없음
--     -20009 다른 사용자가 먼저 수정 (낙관적 락 충돌)
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 문서번호 채번
--    SELECT FOR UPDATE 로 동일 연월 채번을 직렬화한다.
--    최초 INSERT 경합은 DUP_VAL_ON_INDEX 로 잡아 재조회한다.
--------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION UFN_HUB_DOC_NO_HSPF
(
    V_COMP_ID   IN VARCHAR,
    V_DOC_TYPE  IN VARCHAR,
    V_USR_ID    IN VARCHAR
)
RETURN VARCHAR
IS
    L_YYMM  VARCHAR(4);
    L_SEQ   NUMBER(6);
BEGIN
    L_YYMM := TO_CHAR(SYSDATE, 'YYMM');

    BEGIN
        SELECT LAST_SEQ INTO L_SEQ
          FROM HUB_DOC_SEQ_HSPF
         WHERE COMP_ID  = V_COMP_ID
           AND DOC_TYPE = V_DOC_TYPE
           AND YYMM     = L_YYMM
           FOR UPDATE;

        L_SEQ := L_SEQ + 1;

        UPDATE HUB_DOC_SEQ_HSPF
           SET LAST_SEQ    = L_SEQ,
               UPDT_USR_ID = V_USR_ID,
               UPDT_DT     = SYSTIMESTAMP
         WHERE COMP_ID  = V_COMP_ID
           AND DOC_TYPE = V_DOC_TYPE
           AND YYMM     = L_YYMM;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            BEGIN
                L_SEQ := 1;
                INSERT INTO HUB_DOC_SEQ_HSPF (COMP_ID, DOC_TYPE, YYMM, LAST_SEQ, UPDT_USR_ID)
                VALUES (V_COMP_ID, V_DOC_TYPE, L_YYMM, L_SEQ, V_USR_ID);
            EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                    -- 동시에 다른 세션이 먼저 만들었다. 다시 읽어서 증가시킨다.
                    SELECT LAST_SEQ INTO L_SEQ
                      FROM HUB_DOC_SEQ_HSPF
                     WHERE COMP_ID  = V_COMP_ID
                       AND DOC_TYPE = V_DOC_TYPE
                       AND YYMM     = L_YYMM
                       FOR UPDATE;

                    L_SEQ := L_SEQ + 1;

                    UPDATE HUB_DOC_SEQ_HSPF
                       SET LAST_SEQ    = L_SEQ,
                           UPDT_USR_ID = V_USR_ID,
                           UPDT_DT     = SYSTIMESTAMP
                     WHERE COMP_ID  = V_COMP_ID
                       AND DOC_TYPE = V_DOC_TYPE
                       AND YYMM     = L_YYMM;
            END;
    END;

    RETURN V_DOC_TYPE || L_YYMM || LPAD(TO_CHAR(L_SEQ), 4, '0');
END;
/


--------------------------------------------------------------------------------
-- 2. 상태변경 이력 기록
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_HIST_INS_HSPF
(
    V_COMP_ID   IN VARCHAR,
    V_DOC_TYPE  IN VARCHAR,
    V_DOC_NO    IN VARCHAR,
    V_ACT_CD    IN VARCHAR,
    V_FR_STAT   IN VARCHAR,
    V_TO_STAT   IN VARCHAR,
    V_USR_ID    IN VARCHAR,
    V_COMMENT   IN VARCHAR
)
IS
    L_SEQ NUMBER(6);
BEGIN
    SELECT NVL(MAX(SEQ), 0) + 1 INTO L_SEQ
      FROM HUB_DOC_HIST_HSPF
     WHERE COMP_ID  = V_COMP_ID
       AND DOC_TYPE = V_DOC_TYPE
       AND DOC_NO   = V_DOC_NO;

    INSERT INTO HUB_DOC_HIST_HSPF
        (COMP_ID, DOC_TYPE, DOC_NO, SEQ, ACT_CD, FR_STAT_CD, TO_STAT_CD, ACT_USR_ID, ACT_DT, ACT_COMMENT)
    VALUES
        (V_COMP_ID, V_DOC_TYPE, V_DOC_NO, L_SEQ, V_ACT_CD, V_FR_STAT, V_TO_STAT, V_USR_ID, SYSTIMESTAMP, V_COMMENT);
END;
/


--------------------------------------------------------------------------------
-- 3. 소싱센터 (기술팀) - 소싱요청 CRUD / 승인요청
--
--   V_TYPE : S      목록조회
--            S_ONE  단건조회
--            I      신규등록(임시저장)
--            U      수정
--            D      삭제(논리)
--            SUBMIT 승인요청   TMP|REJ -> REQ
--            CANCEL 요청취소   REQ     -> TMP
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_SRC_REQ_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    -- 키 / 조회조건
    V_SRC_NO    IN  VARCHAR,
    V_STAT_CD   IN  VARCHAR,
    V_URG_CD    IN  VARCHAR,   -- [폐지] 긴급도. 호출측 자리 유지용. 값을 보지 않는다.
    V_CAT_CD    IN  VARCHAR,
    V_KEYWORD   IN  VARCHAR,
    V_DT_FR     IN  VARCHAR,
    V_DT_TO     IN  VARCHAR,
    V_MINE_YN   IN  VARCHAR,   -- [폐지] 내 요청만. 화면의 그리드 컬럼 필터로 대체했다.
    -- 등록/수정 값
    V_TITLE     IN  VARCHAR,
    V_ITEM_CD   IN  VARCHAR,
    V_ITEM_NM   IN  VARCHAR,
    V_REQ_QTY   IN  VARCHAR,
    V_UOM       IN  VARCHAR,
    V_NEED_DT   IN  VARCHAR,
    V_SPEC_DESC IN  VARCHAR,
    V_REMARK    IN  VARCHAR,
    V_DEPT_CD   IN  VARCHAR,
    V_VER_TOKEN IN  VARCHAR,
    V_OUT_NO    OUT VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_OWNER     VARCHAR(30);
    L_VER       VARCHAR(30);
    L_NEW_NO    VARCHAR(20);
BEGIN
    V_OUT_NO := NULL;

    ----------------------------------------------------------------------------
    IF V_TYPE = 'S' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT A.COMP_ID,
                   A.SRC_NO,
                   A.TITLE,
                   A.CAT_CD,
                   C1.DTL_NM                                        AS CAT_NM,
                   A.ITEM_CD,
                   A.ITEM_NM,
                   A.REQ_QTY,
                   A.UOM,
                   TO_CHAR(A.NEED_DT, 'YYYY-MM-DD')                 AS NEED_DT,
                   A.SPEC_DESC,
                   A.REMARK,
                   A.STAT_CD,
                   C3.DTL_NM                                        AS STAT_NM,
                   C3.ATTR1                                         AS STAT_CLS,
                   A.REQ_DEPT_CD,
                   B1.DEPT_NM                                       AS REQ_DEPT_NM,
                   A.REQ_USR_ID,
                   U1.USR_NM                                        AS REQ_USR_NM,
                   TO_CHAR(A.REQ_DT,  'YYYY-MM-DD HH24:MI')         AS REQ_DT,
                   A.APPR_USR_ID,
                   U2.USR_NM                                        AS APPR_USR_NM,
                   TO_CHAR(A.APPR_DT, 'YYYY-MM-DD HH24:MI')         AS APPR_DT,
                   A.APPR_COMMENT,
                   TO_CHAR(A.INTRO_DT,'YYYY-MM-DD HH24:MI')         AS INTRO_DT,
                   TO_CHAR(A.INSRT_DT,'YYYY-MM-DD')                 AS INSRT_DT,
                   TO_CHAR(A.UPDT_DT, 'YYYYMMDDHH24MISSFF6')        AS VER_TOKEN,
                   (SELECT COUNT(*) FROM HUB_SRC_INTRO_HSPF X
                     WHERE X.COMP_ID = A.COMP_ID AND X.SRC_NO = A.SRC_NO) AS INTRO_CNT,
                   (SELECT COUNT(*) FROM HUB_PROD_PROP_HSPF P
                     WHERE P.COMP_ID = A.COMP_ID AND P.SRC_NO = A.SRC_NO
                       AND P.USE_YN = 'Y' AND P.STAT_CD <> 'TMP')        AS PROP_CNT,
                   -- 화면 버튼 활성 판단용. 본인 소유 + 편집 가능 상태일 때만 Y
                   CASE WHEN A.REQ_USR_ID = UPPER(V_USR_ID)
                              AND A.STAT_CD IN ('TMP', 'REJ')
                        THEN 'Y' ELSE 'N' END                        AS EDITABLE_YN
              FROM HUB_SRC_REQ_HSPF A
                   LEFT OUTER JOIN HUB_CODE_HSPF C1
                     ON C1.COMP_ID = A.COMP_ID AND C1.MAST_CD = 'SRC_CAT'  AND C1.DTL_CD = A.CAT_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C3
                     ON C3.COMP_ID = A.COMP_ID AND C3.MAST_CD = 'SRC_STAT' AND C3.DTL_CD = A.STAT_CD
                   -- UPPER 로 맞춘다 : 이 테이블은 사용자 ID 를 UPPER 로 저장하는데
                   -- Z_USR_INFO_HSPF.USR_ID 는 소문자 계정이 섞여 있다(예: woong3664).
                   -- 그냥 = 로 걸면 그 계정들만 이름이 빈칸으로 나온다.
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U1
                     ON U1.COMP_ID = A.COMP_ID AND UPPER(U1.USR_ID) = A.REQ_USR_ID
                   LEFT OUTER JOIN B_DEPT_HSPF B1
                     ON B1.COMP_ID = A.COMP_ID AND B1.DEPT_CD = A.REQ_DEPT_CD
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U2
                     ON U2.COMP_ID = A.COMP_ID AND UPPER(U2.USR_ID) = A.APPR_USR_ID
             WHERE A.COMP_ID = V_COMP_ID
               AND A.USE_YN  = 'Y'
               AND (V_STAT_CD IS NULL OR V_STAT_CD IN ('', 'T') OR A.STAT_CD = V_STAT_CD)
               AND (V_CAT_CD  IS NULL OR V_CAT_CD  IN ('', 'T') OR A.CAT_CD  = V_CAT_CD)
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(A.TITLE)        LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(A.ITEM_NM)      LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(A.SRC_NO)       LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND (V_DT_FR   IS NULL OR V_DT_FR = ''
                    OR A.INSRT_DT >= TO_TIMESTAMP(V_DT_FR || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'))
               AND (V_DT_TO   IS NULL OR V_DT_TO = ''
                    OR A.INSRT_DT <  TO_TIMESTAMP(V_DT_TO || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS') + 1)
             ORDER BY A.INSRT_DT DESC, A.SRC_NO DESC;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_ONE' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT A.COMP_ID, A.SRC_NO, A.TITLE, A.CAT_CD,
                   A.ITEM_CD, A.ITEM_NM, A.REQ_QTY, A.UOM,
                   TO_CHAR(A.NEED_DT, 'YYYY-MM-DD')          AS NEED_DT,
                   A.SPEC_DESC, A.REMARK, A.STAT_CD,
                   A.REQ_DEPT_CD, A.REQ_USR_ID, A.APPR_COMMENT,
                   TO_CHAR(A.UPDT_DT, 'YYYYMMDDHH24MISSFF6') AS VER_TOKEN
              FROM HUB_SRC_REQ_HSPF A
             WHERE A.COMP_ID = V_COMP_ID
               AND A.SRC_NO  = V_SRC_NO;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'I' THEN
    ----------------------------------------------------------------------------
        IF V_TITLE IS NULL OR TRIM(V_TITLE) = '' THEN
            RAISE_APPLICATION_ERROR(-20001, '제목은 필수입니다.');
        END IF;

        L_NEW_NO := UFN_HUB_DOC_NO_HSPF(V_COMP_ID, 'SR', V_USR_ID);

        -- URG_CD 는 넣지 않는다. 긴급도 폐지로 테이블 DEFAULT('NORMAL')를 그대로 쓴다.
        INSERT INTO HUB_SRC_REQ_HSPF
            (COMP_ID, SRC_NO, TITLE, CAT_CD, ITEM_CD, ITEM_NM,
             REQ_QTY, UOM, NEED_DT, SPEC_DESC, REMARK, STAT_CD,
             REQ_DEPT_CD, REQ_USR_ID, USE_YN,
             INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
        VALUES
            (V_COMP_ID, L_NEW_NO, TRIM(V_TITLE), NULLIF(V_CAT_CD, ''),
             NULLIF(V_ITEM_CD, ''), NULLIF(V_ITEM_NM, ''),
             TO_NUMBER(NULLIF(V_REQ_QTY, '')), NULLIF(V_UOM, ''),
             TO_DATE(NULLIF(V_NEED_DT, ''), 'YYYY-MM-DD'),
             NULLIF(V_SPEC_DESC, ''), NULLIF(V_REMARK, ''), 'TMP',
             NULLIF(V_DEPT_CD, ''), UPPER(V_USR_ID), 'Y',
             UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

        USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', L_NEW_NO, 'I', NULL, 'TMP', UPPER(V_USR_ID), NULL);

        V_OUT_NO := L_NEW_NO;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE IN ('U', 'D', 'SUBMIT', 'CANCEL') THEN
    ----------------------------------------------------------------------------
        BEGIN
            SELECT STAT_CD, REQ_USR_ID, TO_CHAR(UPDT_DT, 'YYYYMMDDHH24MISSFF6')
              INTO L_STAT, L_OWNER, L_VER
              FROM HUB_SRC_REQ_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '소싱요청 ' || V_SRC_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        -- 소유자 검증. 관리자는 우회한다.
        -- NVL 필수 : V_ROLE_CD 가 NULL 이면 NULL <> 'AD' 가 NULL 이 되어
        --            AND 결과가 NULL -> 조건 불성립 -> 검증을 통과해버린다.
        IF L_OWNER <> UPPER(V_USR_ID) AND NVL(V_ROLE_CD, 'X') <> 'AD' THEN
            RAISE_APPLICATION_ERROR(-20004, '본인이 등록한 소싱요청만 처리할 수 있습니다.');
        END IF;

        -- 낙관적 락. 토큰을 안 보낸 호출은 검사하지 않는다(단건 액션 호출용).
        IF V_VER_TOKEN IS NOT NULL AND V_VER_TOKEN <> '' AND V_VER_TOKEN <> L_VER THEN
            RAISE_APPLICATION_ERROR(-20009, '다른 사용자가 먼저 수정했습니다. 다시 조회한 뒤 시도하세요.');
        END IF;

        IF V_TYPE = 'U' THEN
            IF L_STAT NOT IN ('TMP', 'REJ') THEN
                RAISE_APPLICATION_ERROR(-20003, '임시저장 또는 반려 상태만 수정할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_TITLE IS NULL OR TRIM(V_TITLE) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '제목은 필수입니다.');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET TITLE       = TRIM(V_TITLE),
                   CAT_CD      = NULLIF(V_CAT_CD, ''),
                   ITEM_CD     = NULLIF(V_ITEM_CD, ''),
                   ITEM_NM     = NULLIF(V_ITEM_NM, ''),
                   REQ_QTY     = TO_NUMBER(NULLIF(V_REQ_QTY, '')),
                   UOM         = NULLIF(V_UOM, ''),
                   NEED_DT     = TO_DATE(NULLIF(V_NEED_DT, ''), 'YYYY-MM-DD'),
                   SPEC_DESC   = NULLIF(V_SPEC_DESC, ''),
                   REMARK      = NULLIF(V_REMARK, ''),
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'U', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'D' THEN
            IF L_STAT NOT IN ('TMP', 'REJ') THEN
                RAISE_APPLICATION_ERROR(-20003, '임시저장 또는 반려 상태만 삭제할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET USE_YN      = 'N',
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'D', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'SUBMIT' THEN
            IF L_STAT NOT IN ('TMP', 'REJ') THEN
                RAISE_APPLICATION_ERROR(-20003, '임시저장 또는 반려 상태만 승인요청할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET STAT_CD      = 'REQ',
                   REQ_DT       = SYSTIMESTAMP,
                   APPR_USR_ID  = NULL,
                   APPR_DT      = NULL,
                   APPR_COMMENT = NULL,
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'SUBMIT', L_STAT, 'REQ', UPPER(V_USR_ID), NULLIF(V_REMARK, ''));

        ELSIF V_TYPE = 'CANCEL' THEN
            IF L_STAT <> 'REQ' THEN
                RAISE_APPLICATION_ERROR(-20003, '승인요청 상태만 취소할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET STAT_CD     = 'TMP',
                   REQ_DT      = NULL,
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'CANCEL', L_STAT, 'TMP', UPPER(V_USR_ID), NULL);
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 4. 승인관리 (관리자/구매팀) - 승인 / 반려 / 공급사 소개요청
--
--   V_TYPE : S        승인대기 및 처리이력 목록
--            S_INTRO  특정 소싱건의 소개요청 공급사 목록
--            S_BP     소개요청 대상 공급사 후보 조회
--            APPROVE  승인       REQ -> APR
--            REJECT   반려       REQ -> REJ  (의견 필수)
--            INTRO    소개요청   APR|INTRO -> INTRO  (공급사 1건씩 호출)
--            INTRO_D  소개요청 취소 (아직 제안이 없는 공급사만)
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_APPR_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    V_SRC_NO    IN  VARCHAR,
    V_BP_CD     IN  VARCHAR,
    V_STAT_CD   IN  VARCHAR,
    V_URG_CD    IN  VARCHAR,   -- [폐지] 긴급도. 호출측 자리 유지용. 값을 보지 않는다.
    V_KEYWORD   IN  VARCHAR,
    V_DT_FR     IN  VARCHAR,
    V_DT_TO     IN  VARCHAR,
    V_COMMENT   IN  VARCHAR,
    V_DUE_DT    IN  VARCHAR,
    V_VER_TOKEN IN  VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_VER       VARCHAR(30);
    L_CNT       NUMBER;
BEGIN
    ----------------------------------------------------------------------------
    IF V_TYPE = 'S' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT A.COMP_ID,
                   A.SRC_NO,
                   A.TITLE,
                   A.CAT_CD,
                   C1.DTL_NM                                 AS CAT_NM,
                   A.ITEM_CD,
                   A.ITEM_NM,
                   A.REQ_QTY,
                   A.UOM,
                   TO_CHAR(A.NEED_DT, 'YYYY-MM-DD')          AS NEED_DT,
                   A.SPEC_DESC,
                   A.REMARK,
                   A.STAT_CD,
                   C3.DTL_NM                                 AS STAT_NM,
                   C3.ATTR1                                  AS STAT_CLS,
                   A.REQ_USR_ID,
                   U1.USR_NM                                 AS REQ_USR_NM,
                   B1.DEPT_NM                                AS REQ_DEPT_NM,
                   TO_CHAR(A.REQ_DT,   'YYYY-MM-DD HH24:MI') AS REQ_DT,
                   A.APPR_USR_ID,
                   U2.USR_NM                                 AS APPR_USR_NM,
                   TO_CHAR(A.APPR_DT,  'YYYY-MM-DD HH24:MI') AS APPR_DT,
                   A.APPR_COMMENT,
                   TO_CHAR(A.INTRO_DT, 'YYYY-MM-DD HH24:MI') AS INTRO_DT,
                   TO_CHAR(A.UPDT_DT,  'YYYYMMDDHH24MISSFF6') AS VER_TOKEN,
                   -- 경과일. 승인대기 건의 지연 판단용.
                   -- TIMESTAMP 를 DATE 로 명시 변환한다(TRUNC 는 DATE 를 받는다).
                   TRUNC(SYSDATE) - TRUNC(CAST(A.REQ_DT AS DATE)) AS WAIT_DAYS,
                   (SELECT COUNT(*) FROM HUB_SRC_INTRO_HSPF X
                     WHERE X.COMP_ID = A.COMP_ID AND X.SRC_NO = A.SRC_NO) AS INTRO_CNT,
                   (SELECT COUNT(*) FROM HUB_PROD_PROP_HSPF P
                     WHERE P.COMP_ID = A.COMP_ID AND P.SRC_NO = A.SRC_NO
                       AND P.USE_YN = 'Y' AND P.STAT_CD <> 'TMP')        AS PROP_CNT
              FROM HUB_SRC_REQ_HSPF A
                   LEFT OUTER JOIN HUB_CODE_HSPF C1
                     ON C1.COMP_ID = A.COMP_ID AND C1.MAST_CD = 'SRC_CAT'  AND C1.DTL_CD = A.CAT_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C3
                     ON C3.COMP_ID = A.COMP_ID AND C3.MAST_CD = 'SRC_STAT' AND C3.DTL_CD = A.STAT_CD
                   -- UPPER 로 맞춘다. 사유는 USP_HUB_SRC_REQ_HSPF 의 같은 조인 주석 참고.
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U1
                     ON U1.COMP_ID = A.COMP_ID AND UPPER(U1.USR_ID) = A.REQ_USR_ID
                   LEFT OUTER JOIN B_DEPT_HSPF B1
                     ON B1.COMP_ID = A.COMP_ID AND B1.DEPT_CD = A.REQ_DEPT_CD
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U2
                     ON U2.COMP_ID = A.COMP_ID AND UPPER(U2.USR_ID) = A.APPR_USR_ID
             WHERE A.COMP_ID = V_COMP_ID
               AND A.USE_YN  = 'Y'
               -- 승인관리는 임시저장을 보지 않는다
               AND A.STAT_CD <> 'TMP'
               AND (V_STAT_CD IS NULL OR V_STAT_CD IN ('', 'T') OR A.STAT_CD = V_STAT_CD)
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(A.TITLE)   LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(A.ITEM_NM) LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(A.SRC_NO)  LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND (V_DT_FR   IS NULL OR V_DT_FR = ''
                    OR A.REQ_DT >= TO_TIMESTAMP(V_DT_FR || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'))
               AND (V_DT_TO   IS NULL OR V_DT_TO = ''
                    OR A.REQ_DT <  TO_TIMESTAMP(V_DT_TO || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS') + 1)
             -- 미결(REQ) 먼저, 그 안에서는 오래 기다린 건 먼저.
             -- 긴급도 폐지로 2순위 정렬키는 없앴다.
             ORDER BY CASE A.STAT_CD WHEN 'REQ' THEN 0 ELSE 1 END,
                      A.REQ_DT;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_INTRO' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT I.COMP_ID,
                   I.SRC_NO,
                   I.BP_CD,
                   BP.BP_NM,
                   BP.ORIGIN,
                   I.INTRO_STAT_CD,
                   C.DTL_NM                                    AS INTRO_STAT_NM,
                   C.ATTR1                                     AS INTRO_STAT_CLS,
                   TO_CHAR(I.INTRO_DT, 'YYYY-MM-DD HH24:MI')   AS INTRO_DT,
                   TO_CHAR(I.DUE_DT,   'YYYY-MM-DD')           AS DUE_DT,
                   TO_CHAR(I.RESP_DT,  'YYYY-MM-DD HH24:MI')   AS RESP_DT,
                   I.REMARK,
                   TO_CHAR(I.UPDT_DT,  'YYYYMMDDHH24MISSFF6')  AS VER_TOKEN,
                   (SELECT COUNT(*) FROM HUB_PROD_PROP_HSPF P
                     WHERE P.COMP_ID = I.COMP_ID AND P.SRC_NO = I.SRC_NO
                       AND P.BP_CD = I.BP_CD AND P.USE_YN = 'Y'
                       AND P.STAT_CD <> 'TMP')                 AS PROP_CNT
              FROM HUB_SRC_INTRO_HSPF I
                   LEFT OUTER JOIN B_BIZ_HSPF BP
                     ON BP.COMP_ID = I.COMP_ID AND BP.BP_CD = I.BP_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C
                     ON C.COMP_ID = I.COMP_ID AND C.MAST_CD = 'INTRO_STAT' AND C.DTL_CD = I.INTRO_STAT_CD
             WHERE I.COMP_ID = V_COMP_ID
               AND I.SRC_NO  = V_SRC_NO
             ORDER BY I.INTRO_DT, I.BP_CD;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_BP' THEN
    -- 소개요청 대상 공급사 후보. 이미 요청한 공급사는 제외한다.
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT BP.BP_CD,
                   BP.BP_NM,
                   BP.ORIGIN,
                   BP.MAKER,
                   BP.EMAIL,
                   BP.TEL_NO
              FROM B_BIZ_HSPF BP
             WHERE BP.COMP_ID = V_COMP_ID
               AND NVL(BP.USE_YN, 'Y') = 'Y'
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(BP.BP_NM) LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(BP.BP_CD) LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND NOT EXISTS (SELECT 1 FROM HUB_SRC_INTRO_HSPF I
                                WHERE I.COMP_ID = V_COMP_ID
                                  AND I.SRC_NO  = V_SRC_NO
                                  AND I.BP_CD   = BP.BP_CD)
             ORDER BY BP.BP_NM;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE IN ('APPROVE', 'REJECT', 'INTRO', 'INTRO_D') THEN
    ----------------------------------------------------------------------------
        -- 승인관리 액션은 관리자/구매팀만 허용한다.
        -- NVL 필수 : NULL NOT IN (...) 은 NULL 이라 조건이 성립하지 않아
        --            롤을 못 읽은 사용자가 승인 처리를 통과해버린다.
        IF NVL(V_ROLE_CD, 'X') <> 'AD' THEN
            RAISE_APPLICATION_ERROR(-20004, '승인 권한이 없습니다.');
        END IF;

        BEGIN
            SELECT STAT_CD, TO_CHAR(UPDT_DT, 'YYYYMMDDHH24MISSFF6')
              INTO L_STAT, L_VER
              FROM HUB_SRC_REQ_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '소싱요청 ' || V_SRC_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        IF V_VER_TOKEN IS NOT NULL AND V_VER_TOKEN <> '' AND V_VER_TOKEN <> L_VER THEN
            RAISE_APPLICATION_ERROR(-20009, '다른 사용자가 먼저 처리했습니다. 다시 조회한 뒤 시도하세요.');
        END IF;

        IF V_TYPE = 'APPROVE' THEN
            IF L_STAT <> 'REQ' THEN
                RAISE_APPLICATION_ERROR(-20003, '승인요청 상태만 승인할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET STAT_CD      = 'APR',
                   APPR_USR_ID  = UPPER(V_USR_ID),
                   APPR_DT      = SYSTIMESTAMP,
                   APPR_COMMENT = NULLIF(V_COMMENT, ''),
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'APPROVE', L_STAT, 'APR', UPPER(V_USR_ID), NULLIF(V_COMMENT, ''));

        ELSIF V_TYPE = 'REJECT' THEN
            IF L_STAT <> 'REQ' THEN
                RAISE_APPLICATION_ERROR(-20003, '승인요청 상태만 반려할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_COMMENT IS NULL OR TRIM(V_COMMENT) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '반려 의견은 필수입니다.');
            END IF;

            UPDATE HUB_SRC_REQ_HSPF
               SET STAT_CD      = 'REJ',
                   APPR_USR_ID  = UPPER(V_USR_ID),
                   APPR_DT      = SYSTIMESTAMP,
                   APPR_COMMENT = TRIM(V_COMMENT),
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'REJECT', L_STAT, 'REJ', UPPER(V_USR_ID), TRIM(V_COMMENT));

        ELSIF V_TYPE = 'INTRO' THEN
            IF L_STAT NOT IN ('APR', 'INTRO') THEN
                RAISE_APPLICATION_ERROR(-20003, '승인된 소싱요청만 공급사 소개요청이 가능합니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_BP_CD IS NULL OR TRIM(V_BP_CD) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '소개요청 대상 공급사는 필수입니다.');
            END IF;

            SELECT COUNT(*) INTO L_CNT
              FROM B_BIZ_HSPF
             WHERE COMP_ID = V_COMP_ID AND BP_CD = V_BP_CD;
            IF L_CNT = 0 THEN
                RAISE_APPLICATION_ERROR(-20002, '공급사 ' || V_BP_CD || ' 을(를) 찾을 수 없습니다.');
            END IF;

            -- 재요청은 무시하고 넘어간다(멱등). 여러 공급사를 한 트랜잭션에서 반복 호출한다.
            BEGIN
                -- REMARK 는 화면의 '요청 메모'(공급사에 전달할 참고사항)다.
                -- 공급사별 행에 남겨야 한다. 헤더 이력에만 넣으면 두 번째 공급사부터는
                -- 헤더 상태가 이미 INTRO 라 이력이 안 써지고 메모가 사라진다.
                INSERT INTO HUB_SRC_INTRO_HSPF
                    (COMP_ID, SRC_NO, BP_CD, INTRO_STAT_CD, INTRO_DT, INTRO_USR_ID,
                     DUE_DT, REMARK, INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
                VALUES
                    (V_COMP_ID, V_SRC_NO, V_BP_CD, 'REQ', SYSTIMESTAMP, UPPER(V_USR_ID),
                     TO_DATE(NULLIF(V_DUE_DT, ''), 'YYYY-MM-DD'), NULLIF(V_COMMENT, ''),
                     UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

                USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'IN', V_SRC_NO, 'INTRO', NULL, 'REQ', UPPER(V_USR_ID), V_BP_CD);
            EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                    NULL;
            END;

            IF L_STAT <> 'INTRO' THEN
                UPDATE HUB_SRC_REQ_HSPF
                   SET STAT_CD     = 'INTRO',
                       INTRO_DT    = SYSTIMESTAMP,
                       UPDT_USR_ID = UPPER(V_USR_ID),
                       UPDT_DT     = SYSTIMESTAMP
                 WHERE COMP_ID = V_COMP_ID
                   AND SRC_NO  = V_SRC_NO;

                USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'INTRO', L_STAT, 'INTRO', UPPER(V_USR_ID), NULLIF(V_COMMENT, ''));
            END IF;

        ELSIF V_TYPE = 'INTRO_D' THEN
            -- 제안이 이미 접수된 공급사는 취소하지 않는다.
            SELECT COUNT(*) INTO L_CNT
              FROM HUB_PROD_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO
               AND BP_CD   = V_BP_CD
               AND USE_YN  = 'Y'
               AND STAT_CD <> 'TMP';
            IF L_CNT > 0 THEN
                RAISE_APPLICATION_ERROR(-20003, '이미 제안이 접수된 공급사는 소개요청을 취소할 수 없습니다.');
            END IF;

            DELETE FROM HUB_SRC_INTRO_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND SRC_NO  = V_SRC_NO
               AND BP_CD   = V_BP_CD;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'IN', V_SRC_NO, 'INTRO_D', 'REQ', NULL, UPPER(V_USR_ID), V_BP_CD);

            -- 남은 소개요청이 없으면 승인 상태로 되돌린다.
            SELECT COUNT(*) INTO L_CNT
              FROM HUB_SRC_INTRO_HSPF
             WHERE COMP_ID = V_COMP_ID AND SRC_NO = V_SRC_NO;

            IF L_CNT = 0 THEN
                UPDATE HUB_SRC_REQ_HSPF
                   SET STAT_CD     = 'APR',
                       INTRO_DT    = NULL,
                       UPDT_USR_ID = UPPER(V_USR_ID),
                       UPDT_DT     = SYSTIMESTAMP
                 WHERE COMP_ID = V_COMP_ID
                   AND SRC_NO  = V_SRC_NO;

                USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'SR', V_SRC_NO, 'INTRO_D', 'INTRO', 'APR', UPPER(V_USR_ID), NULL);
            END IF;
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 5. 제품소개 및 제안 (공급사) - 제안 CRUD / 제출 / 평가
--
--   V_TYPE : S       제안 목록
--            S_ONE   단건조회
--            S_SRC   소개요청 받은 소싱건 목록 (공급사 콤보용)
--            I       신규등록(작성중)
--            U       수정
--            D       삭제(논리)
--            SUBMIT  제출  TMP -> SUB
--            EVAL    평가시작 SUB -> EVAL
--            ADP     채택  SUB|EVAL -> ADP
--            REJ     반려  SUB|EVAL -> REJ  (의견 필수)
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_PROD_PROP_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    V_MY_BP_CD  IN  VARCHAR,
    -- 키 / 조회조건
    V_PROP_NO   IN  VARCHAR,
    V_SRC_NO    IN  VARCHAR,
    V_STAT_CD   IN  VARCHAR,
    V_KEYWORD   IN  VARCHAR,
    V_DT_FR     IN  VARCHAR,
    V_DT_TO     IN  VARCHAR,
    -- 등록/수정 값
    V_PROD_NM   IN  VARCHAR,
    V_MAKER     IN  VARCHAR,
    V_ORIGIN    IN  VARCHAR,
    V_MODEL_NO  IN  VARCHAR,
    V_UNIT_PRC  IN  VARCHAR,
    V_CURR_CD   IN  VARCHAR,
    V_MOQ       IN  VARCHAR,
    V_UOM       IN  VARCHAR,
    V_LEAD_TIME IN  VARCHAR,
    V_PROP_DESC IN  VARCHAR,
    V_COMMENT   IN  VARCHAR,
    V_VER_TOKEN IN  VARCHAR,
    V_OUT_NO    OUT VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_BP        VARCHAR(20);
    L_SRC_NO    VARCHAR(20);
    L_VER       VARCHAR(30);
    L_NEW_NO    VARCHAR(20);
    L_CNT       NUMBER;
    L_SUPP_YN   VARCHAR(1);
BEGIN
    V_OUT_NO  := NULL;
    /*
     * 공급사 사용자는 자사 데이터만 다룬다.
     *
     * BOOLEAN 이 아니라 VARCHAR 플래그를 쓴다.
     *   PL/SQL BOOLEAN 변수는 SQL 문 안에서 참조할 수 없다.
     *   WHERE (NOT L_IS_SUPP OR ...) 처럼 쓰면 파서가 거부해 프로시저가
     *   INVALID 상태가 되고, 호출 시점에 컴파일 오류가 올라온다.
     *   아래 커서들이 이 플래그를 WHERE 절에서 직접 쓰기 때문에 VARCHAR 여야 한다.
     *
     * NVL 로 감싸는 것도 중요하다. V_ROLE_CD 가 NULL 이면 NOT IN 결과가 NULL 이라
     * 판정이 사내 사용자로 흘러 롤을 못 읽은 사용자에게 전체 제안이 열린다.
     * 알 수 없는 롤은 가장 제한적인 공급사로 본다.
     */
    IF NVL(V_ROLE_CD, 'X') IN ('AD', 'HUB_TECH') THEN
        L_SUPP_YN := 'N';
    ELSE
        L_SUPP_YN := 'Y';
    END IF;

    ----------------------------------------------------------------------------
    IF V_TYPE = 'S' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT P.COMP_ID,
                   P.PROP_NO,
                   P.SRC_NO,
                   S.TITLE                                    AS SRC_TITLE,
                   P.BP_CD,
                   BP.BP_NM,
                   P.PROD_NM,
                   P.MAKER,
                   P.ORIGIN,
                   P.MODEL_NO,
                   P.UNIT_PRC,
                   P.CURR_CD,
                   P.MOQ,
                   P.UOM,
                   P.LEAD_TIME,
                   P.PROP_DESC,
                   P.STAT_CD,
                   C.DTL_NM                                   AS STAT_NM,
                   C.ATTR1                                    AS STAT_CLS,
                   TO_CHAR(P.SUB_DT,   'YYYY-MM-DD HH24:MI')  AS SUB_DT,
                   P.EVAL_USR_ID,
                   U.USR_NM                                   AS EVAL_USR_NM,
                   TO_CHAR(P.EVAL_DT,  'YYYY-MM-DD HH24:MI')  AS EVAL_DT,
                   P.EVAL_COMMENT,
                   TO_CHAR(P.INSRT_DT, 'YYYY-MM-DD')          AS INSRT_DT,
                   TO_CHAR(P.UPDT_DT,  'YYYYMMDDHH24MISSFF6') AS VER_TOKEN,
                   (SELECT COUNT(*) FROM HUB_PROD_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.PROP_NO = P.PROP_NO) AS FILE_CNT,
                   -- 첨부 구분별 보유 여부. R3 의 MSDS/TDS/COA 체크 표시용
                   (SELECT MAX('Y') FROM HUB_PROD_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.PROP_NO = P.PROP_NO
                       AND F.TYPE_CD = 'MSDS')                AS MSDS_YN,
                   (SELECT MAX('Y') FROM HUB_PROD_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.PROP_NO = P.PROP_NO
                       AND F.TYPE_CD = 'TDS')                 AS TDS_YN,
                   (SELECT MAX('Y') FROM HUB_PROD_PROP_FILE_HSPF F
                     WHERE F.COMP_ID = P.COMP_ID AND F.PROP_NO = P.PROP_NO
                       AND F.TYPE_CD = 'COA')                 AS COA_YN,
                   CASE WHEN P.STAT_CD = 'TMP' THEN 'Y' ELSE 'N' END AS EDITABLE_YN
              FROM HUB_PROD_PROP_HSPF P
                   LEFT OUTER JOIN HUB_SRC_REQ_HSPF S
                     ON S.COMP_ID = P.COMP_ID AND S.SRC_NO = P.SRC_NO
                   LEFT OUTER JOIN B_BIZ_HSPF BP
                     ON BP.COMP_ID = P.COMP_ID AND BP.BP_CD = P.BP_CD
                   LEFT OUTER JOIN HUB_CODE_HSPF C
                     ON C.COMP_ID = P.COMP_ID AND C.MAST_CD = 'PROP_STAT' AND C.DTL_CD = P.STAT_CD
                   -- UPPER 로 맞춘다. 사유는 USP_HUB_SRC_REQ_HSPF 의 같은 조인 주석 참고.
                   LEFT OUTER JOIN Z_USR_INFO_HSPF U
                     ON U.COMP_ID = P.COMP_ID AND UPPER(U.USR_ID) = P.EVAL_USR_ID
             WHERE P.COMP_ID = V_COMP_ID
               AND P.USE_YN  = 'Y'
               -- 공급사는 자사 제안만. 화면 파라미터가 아니라 세션 BP_CD 로 강제한다.
               AND (L_SUPP_YN = 'N' OR P.BP_CD = V_MY_BP_CD)
               -- 사내 사용자에게는 공급사의 작성중 제안을 보여주지 않는다.
               AND (L_SUPP_YN = 'Y' OR P.STAT_CD <> 'TMP')
               AND (V_SRC_NO  IS NULL OR V_SRC_NO  = '' OR P.SRC_NO  = V_SRC_NO)
               AND (V_STAT_CD IS NULL OR V_STAT_CD IN ('', 'T') OR P.STAT_CD = V_STAT_CD)
               AND (V_KEYWORD IS NULL OR V_KEYWORD = ''
                    OR UPPER(P.PROD_NM)  LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.PROP_NO)  LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(BP.BP_NM)   LIKE '%' || UPPER(V_KEYWORD) || '%'
                    OR UPPER(P.PROP_DESC) LIKE '%' || UPPER(V_KEYWORD) || '%')
               AND (V_DT_FR   IS NULL OR V_DT_FR = ''
                    OR P.INSRT_DT >= TO_TIMESTAMP(V_DT_FR || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'))
               AND (V_DT_TO   IS NULL OR V_DT_TO = ''
                    OR P.INSRT_DT <  TO_TIMESTAMP(V_DT_TO || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS') + 1)
             ORDER BY P.INSRT_DT DESC, P.PROP_NO DESC;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_ONE' THEN
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT P.COMP_ID, P.PROP_NO, P.SRC_NO, P.BP_CD, P.PROD_NM,
                   P.MAKER, P.ORIGIN, P.MODEL_NO, P.UNIT_PRC, P.CURR_CD,
                   P.MOQ, P.UOM, P.LEAD_TIME, P.PROP_DESC, P.STAT_CD,
                   P.EVAL_COMMENT,
                   TO_CHAR(P.UPDT_DT, 'YYYYMMDDHH24MISSFF6') AS VER_TOKEN
              FROM HUB_PROD_PROP_HSPF P
             WHERE P.COMP_ID = V_COMP_ID
               AND P.PROP_NO = V_PROP_NO
               AND (L_SUPP_YN = 'N' OR P.BP_CD = V_MY_BP_CD);

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'S_SRC' THEN
    -- 공급사가 제안을 붙일 수 있는 소싱건. 소개요청 받은 건만 노출한다.
    ----------------------------------------------------------------------------
        OPEN V_CURSOR FOR
            SELECT S.SRC_NO                                    AS DTL_CD,
                   '[' || S.SRC_NO || '] ' || S.TITLE          AS DTL_NM,
                   S.TITLE,
                   S.ITEM_NM,
                   S.SPEC_DESC,
                   TO_CHAR(S.NEED_DT, 'YYYY-MM-DD')            AS NEED_DT,
                   TO_CHAR(I.DUE_DT,  'YYYY-MM-DD')            AS DUE_DT,
                   I.INTRO_STAT_CD,
                   I.REMARK                                    AS INTRO_REMARK
              FROM HUB_SRC_INTRO_HSPF I
                   INNER JOIN HUB_SRC_REQ_HSPF S
                     ON S.COMP_ID = I.COMP_ID AND S.SRC_NO = I.SRC_NO
             WHERE I.COMP_ID = V_COMP_ID
               AND S.USE_YN  = 'Y'
               AND S.STAT_CD = 'INTRO'
               AND I.INTRO_STAT_CD <> 'DECL'
               AND (L_SUPP_YN = 'N' OR I.BP_CD = V_MY_BP_CD)
             ORDER BY I.INTRO_DT DESC;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE = 'I' THEN
    ----------------------------------------------------------------------------
        IF V_PROD_NM IS NULL OR TRIM(V_PROD_NM) = '' THEN
            RAISE_APPLICATION_ERROR(-20001, '제품명은 필수입니다.');
        END IF;

        -- 제안 주체 결정. 공급사는 세션 BP_CD 로 고정한다.
        IF L_SUPP_YN = 'Y' THEN
            IF V_MY_BP_CD IS NULL OR TRIM(V_MY_BP_CD) = '' THEN
                RAISE_APPLICATION_ERROR(-20004, '공급사 정보가 없는 사용자는 제안을 등록할 수 없습니다.');
            END IF;
            L_BP := V_MY_BP_CD;
        ELSE
            L_BP := NVL(NULLIF(V_MY_BP_CD, ''), '00000');
        END IF;

        -- 소싱건을 지정했다면 소개요청 받은 건인지 확인한다.
        IF V_SRC_NO IS NOT NULL AND V_SRC_NO <> '' THEN
            SELECT COUNT(*) INTO L_CNT
              FROM HUB_SRC_INTRO_HSPF I
                   INNER JOIN HUB_SRC_REQ_HSPF S
                     ON S.COMP_ID = I.COMP_ID AND S.SRC_NO = I.SRC_NO
             WHERE I.COMP_ID = V_COMP_ID
               AND I.SRC_NO  = V_SRC_NO
               AND I.BP_CD   = L_BP
               AND S.STAT_CD = 'INTRO';
            IF L_CNT = 0 AND L_SUPP_YN = 'Y' THEN
                RAISE_APPLICATION_ERROR(-20004, '소개요청을 받지 않은 소싱건에는 제안할 수 없습니다.');
            END IF;
        END IF;

        L_NEW_NO := UFN_HUB_DOC_NO_HSPF(V_COMP_ID, 'PP', V_USR_ID);

        INSERT INTO HUB_PROD_PROP_HSPF
            (COMP_ID, PROP_NO, SRC_NO, BP_CD, PROD_NM, MAKER, ORIGIN, MODEL_NO,
             UNIT_PRC, CURR_CD, MOQ, UOM, LEAD_TIME, PROP_DESC, STAT_CD, USE_YN,
             INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
        VALUES
            (V_COMP_ID, L_NEW_NO, NULLIF(V_SRC_NO, ''), L_BP, TRIM(V_PROD_NM),
             NULLIF(V_MAKER, ''), NULLIF(V_ORIGIN, ''), NULLIF(V_MODEL_NO, ''),
             TO_NUMBER(NULLIF(V_UNIT_PRC, '')), NULLIF(V_CURR_CD, ''),
             TO_NUMBER(NULLIF(V_MOQ, '')), NULLIF(V_UOM, ''),
             TO_NUMBER(NULLIF(V_LEAD_TIME, '')), NULLIF(V_PROP_DESC, ''), 'TMP', 'Y',
             UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

        USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', L_NEW_NO, 'I', NULL, 'TMP', UPPER(V_USR_ID), NULL);

        V_OUT_NO := L_NEW_NO;

    ----------------------------------------------------------------------------
    ELSIF V_TYPE IN ('U', 'D', 'SUBMIT', 'EVAL', 'ADP', 'REJ') THEN
    ----------------------------------------------------------------------------
        BEGIN
            SELECT STAT_CD, BP_CD, SRC_NO, TO_CHAR(UPDT_DT, 'YYYYMMDDHH24MISSFF6')
              INTO L_STAT, L_BP, L_SRC_NO, L_VER
              FROM HUB_PROD_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '제안 ' || V_PROP_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        IF V_VER_TOKEN IS NOT NULL AND V_VER_TOKEN <> '' AND V_VER_TOKEN <> L_VER THEN
            RAISE_APPLICATION_ERROR(-20009, '다른 사용자가 먼저 수정했습니다. 다시 조회한 뒤 시도하세요.');
        END IF;

        -- 작성 계열 액션은 소유 공급사만, 평가 계열은 사내 사용자만.
        -- NVL 로 감싸는 이유 : V_MY_BP_CD 가 NULL 이면 L_BP <> NULL 이 NULL 이라
        -- 조건이 성립하지 않고, 공급사코드가 없는 계정이 남의 제안을 수정할 수 있다.
        -- 서로 다른 기본값을 주어 양쪽이 NULL 이면 불일치로 판정한다.
        IF V_TYPE IN ('U', 'D', 'SUBMIT') THEN
            IF L_SUPP_YN = 'Y' AND NVL(L_BP, '~NONE~') <> NVL(V_MY_BP_CD, '~MINE~') THEN
                RAISE_APPLICATION_ERROR(-20004, '자사 제안만 처리할 수 있습니다.');
            END IF;
        ELSE
            IF L_SUPP_YN = 'Y' THEN
                RAISE_APPLICATION_ERROR(-20004, '제안 평가 권한이 없습니다.');
            END IF;
        END IF;

        IF V_TYPE = 'U' THEN
            IF L_STAT <> 'TMP' THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 상태만 수정할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_PROD_NM IS NULL OR TRIM(V_PROD_NM) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '제품명은 필수입니다.');
            END IF;

            UPDATE HUB_PROD_PROP_HSPF
               SET SRC_NO      = NULLIF(V_SRC_NO, ''),
                   PROD_NM     = TRIM(V_PROD_NM),
                   MAKER       = NULLIF(V_MAKER, ''),
                   ORIGIN      = NULLIF(V_ORIGIN, ''),
                   MODEL_NO    = NULLIF(V_MODEL_NO, ''),
                   UNIT_PRC    = TO_NUMBER(NULLIF(V_UNIT_PRC, '')),
                   CURR_CD     = NULLIF(V_CURR_CD, ''),
                   MOQ         = TO_NUMBER(NULLIF(V_MOQ, '')),
                   UOM         = NULLIF(V_UOM, ''),
                   LEAD_TIME   = TO_NUMBER(NULLIF(V_LEAD_TIME, '')),
                   PROP_DESC   = NULLIF(V_PROP_DESC, ''),
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', V_PROP_NO, 'U', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'D' THEN
            IF L_STAT <> 'TMP' THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 상태만 삭제할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_PROD_PROP_HSPF
               SET USE_YN      = 'N',
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', V_PROP_NO, 'D', L_STAT, L_STAT, UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'SUBMIT' THEN
            IF L_STAT <> 'TMP' THEN
                RAISE_APPLICATION_ERROR(-20003, '작성중 상태만 제출할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_PROD_PROP_HSPF
               SET STAT_CD     = 'SUB',
                   SUB_DT      = SYSTIMESTAMP,
                   UPDT_USR_ID = UPPER(V_USR_ID),
                   UPDT_DT     = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO;

            -- 소개요청 건이면 응답 상태를 제안완료로 올린다.
            IF L_SRC_NO IS NOT NULL THEN
                UPDATE HUB_SRC_INTRO_HSPF
                   SET INTRO_STAT_CD = 'PROP',
                       RESP_DT       = SYSTIMESTAMP,
                       UPDT_USR_ID   = UPPER(V_USR_ID),
                       UPDT_DT       = SYSTIMESTAMP
                 WHERE COMP_ID = V_COMP_ID
                   AND SRC_NO  = L_SRC_NO
                   AND BP_CD   = L_BP;
            END IF;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', V_PROP_NO, 'SUBMIT', L_STAT, 'SUB', UPPER(V_USR_ID), NULL);

        ELSIF V_TYPE = 'EVAL' THEN
            IF L_STAT <> 'SUB' THEN
                RAISE_APPLICATION_ERROR(-20003, '검토대기 상태만 평가를 시작할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;

            UPDATE HUB_PROD_PROP_HSPF
               SET STAT_CD      = 'EVAL',
                   EVAL_USR_ID  = UPPER(V_USR_ID),
                   EVAL_DT      = SYSTIMESTAMP,
                   EVAL_COMMENT = NULLIF(V_COMMENT, ''),
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', V_PROP_NO, 'EVAL', L_STAT, 'EVAL', UPPER(V_USR_ID), NULLIF(V_COMMENT, ''));

        ELSIF V_TYPE IN ('ADP', 'REJ') THEN
            IF L_STAT NOT IN ('SUB', 'EVAL') THEN
                RAISE_APPLICATION_ERROR(-20003, '검토대기 또는 평가진행 상태만 처리할 수 있습니다. (현재: ' || L_STAT || ')');
            END IF;
            IF V_TYPE = 'REJ' AND (V_COMMENT IS NULL OR TRIM(V_COMMENT) = '') THEN
                RAISE_APPLICATION_ERROR(-20001, '반려 의견은 필수입니다.');
            END IF;

            UPDATE HUB_PROD_PROP_HSPF
               SET STAT_CD      = V_TYPE,
                   EVAL_USR_ID  = UPPER(V_USR_ID),
                   EVAL_DT      = SYSTIMESTAMP,
                   EVAL_COMMENT = NULLIF(V_COMMENT, ''),
                   UPDT_USR_ID  = UPPER(V_USR_ID),
                   UPDT_DT      = SYSTIMESTAMP
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO;

            USP_HUB_HIST_INS_HSPF(V_COMP_ID, 'PP', V_PROP_NO, V_TYPE, L_STAT, V_TYPE, UPPER(V_USR_ID), NULLIF(V_COMMENT, ''));
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 6. 제품제안 첨부파일
--
--   V_TYPE : S  목록   I  등록   D  삭제
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_PROD_PROP_FILE_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    V_MY_BP_CD  IN  VARCHAR,
    V_PROP_NO   IN  VARCHAR,
    V_TYPE_CD   IN  VARCHAR,
    V_SEQ       IN  VARCHAR,
    V_FILE_NM   IN  VARCHAR,
    V_SYS_NM    IN  VARCHAR,
    V_FILE_SIZE IN  VARCHAR,
    V_OUT_SEQ   OUT VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_BP        VARCHAR(20);
    L_SEQ       NUMBER(5);
    L_SUPP_YN   VARCHAR(1);
BEGIN
    V_OUT_SEQ := NULL;
    -- BOOLEAN 이 아니라 VARCHAR 플래그를 쓰는 이유(SQL 문에서 참조)와
    -- NULL 롤을 공급사로 취급하는 이유는 USP_HUB_PROD_PROP_HSPF 주석 참고.
    IF NVL(V_ROLE_CD, 'X') IN ('AD', 'HUB_TECH') THEN
        L_SUPP_YN := 'N';
    ELSE
        L_SUPP_YN := 'Y';
    END IF;

    IF V_TYPE = 'S' THEN
        OPEN V_CURSOR FOR
            SELECT F.COMP_ID, F.PROP_NO, F.TYPE_CD,
                   C.DTL_NM                                   AS TYPE_NM,
                   F.SEQ, F.FILE_NAME, F.FILE_IN_SYSTEM_NM, F.FILE_SIZE,
                   F.INSRT_USR_ID,
                   TO_CHAR(F.INSRT_DT, 'YYYY-MM-DD HH24:MI')  AS INSRT_DT
              FROM HUB_PROD_PROP_FILE_HSPF F
                   INNER JOIN HUB_PROD_PROP_HSPF P
                     ON P.COMP_ID = F.COMP_ID AND P.PROP_NO = F.PROP_NO
                   LEFT OUTER JOIN HUB_CODE_HSPF C
                     ON C.COMP_ID = F.COMP_ID AND C.MAST_CD = 'PROP_FILE' AND C.DTL_CD = F.TYPE_CD
             WHERE F.COMP_ID = V_COMP_ID
               AND F.PROP_NO = V_PROP_NO
               AND (L_SUPP_YN = 'N' OR P.BP_CD = V_MY_BP_CD)
             ORDER BY C.SORT_SEQ, F.TYPE_CD, F.SEQ;

    ELSIF V_TYPE IN ('I', 'D') THEN
        BEGIN
            SELECT STAT_CD, BP_CD INTO L_STAT, L_BP
              FROM HUB_PROD_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '제안 ' || V_PROP_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        IF L_SUPP_YN = 'Y' AND NVL(L_BP, '~NONE~') <> NVL(V_MY_BP_CD, '~MINE~') THEN
            RAISE_APPLICATION_ERROR(-20004, '자사 제안만 처리할 수 있습니다.');
        END IF;

        -- 제출 이후에는 첨부를 바꿀 수 없다. 평가 근거가 흔들리면 안 된다.
        IF L_STAT <> 'TMP' THEN
            RAISE_APPLICATION_ERROR(-20003, '작성중 상태만 첨부를 변경할 수 있습니다. (현재: ' || L_STAT || ')');
        END IF;

        IF V_TYPE = 'I' THEN
            IF V_FILE_NM IS NULL OR TRIM(V_FILE_NM) = '' OR V_SYS_NM IS NULL OR TRIM(V_SYS_NM) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '파일 정보가 올바르지 않습니다.');
            END IF;

            SELECT NVL(MAX(SEQ), 0) + 1 INTO L_SEQ
              FROM HUB_PROD_PROP_FILE_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO
               AND TYPE_CD = V_TYPE_CD;

            INSERT INTO HUB_PROD_PROP_FILE_HSPF
                (COMP_ID, PROP_NO, TYPE_CD, SEQ, FILE_NAME, FILE_IN_SYSTEM_NM, FILE_SIZE,
                 INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
            VALUES
                (V_COMP_ID, V_PROP_NO, V_TYPE_CD, L_SEQ, V_FILE_NM, V_SYS_NM,
                 TO_NUMBER(NULLIF(V_FILE_SIZE, '')),
                 UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

            V_OUT_SEQ := TO_CHAR(L_SEQ);
        ELSE
            DELETE FROM HUB_PROD_PROP_FILE_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND PROP_NO = V_PROP_NO
               AND TYPE_CD = V_TYPE_CD
               AND SEQ     = TO_NUMBER(V_SEQ);
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 7. HUB 코드 조회 (콤보박스)
--    기존 Combobox.jsp / USP_B_COMBOBOX_HSPF 와 분리한다.
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_CODE_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_MAST_CD   IN  VARCHAR,
    V_ALL_YN    IN  VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN V_CURSOR FOR
        SELECT DTL_CD, DTL_NM, ATTR1, SORT_SEQ
          FROM ( SELECT 'T' AS DTL_CD, '전체' AS DTL_NM, NULL AS ATTR1, -1 AS SORT_SEQ
                   FROM DUAL
                  WHERE V_ALL_YN = 'Y'
                 UNION ALL
                 SELECT DTL_CD, DTL_NM, ATTR1, SORT_SEQ
                   FROM HUB_CODE_HSPF
                  WHERE COMP_ID = V_COMP_ID
                    AND MAST_CD = V_MAST_CD
                    AND USE_YN  = 'Y' )
         ORDER BY SORT_SEQ, DTL_CD;
END;
/


--------------------------------------------------------------------------------
-- 8. 컴파일 오류 확인
--------------------------------------------------------------------------------
-- SELECT NAME, TYPE, LINE, POSITION, TEXT FROM ALL_ERRORS
--  WHERE OWNER = USER
--    AND NAME IN ('UFN_HUB_DOC_NO_HSPF','USP_HUB_HIST_INS_HSPF','USP_HUB_SRC_REQ_HSPF',
--                 'USP_HUB_APPR_HSPF','USP_HUB_PROD_PROP_HSPF','USP_HUB_PROD_PROP_FILE_HSPF',
--                 'USP_HUB_CODE_HSPF')
--  ORDER BY NAME, LINE;


--------------------------------------------------------------------------------
-- 9. 롤백
--------------------------------------------------------------------------------
-- DROP PROCEDURE USP_HUB_CODE_HSPF;
-- DROP PROCEDURE USP_HUB_PROD_PROP_FILE_HSPF;
-- DROP PROCEDURE USP_HUB_PROD_PROP_HSPF;
-- DROP PROCEDURE USP_HUB_APPR_HSPF;
-- DROP PROCEDURE USP_HUB_SRC_REQ_HSPF;
-- DROP PROCEDURE USP_HUB_HIST_INS_HSPF;
-- DROP FUNCTION  UFN_HUB_DOC_NO_HSPF;
